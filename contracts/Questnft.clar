
(define-non-fungible-token quest-nft uint)

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-listing-not-found (err u102))
(define-constant err-wrong-commission (err u103))
(define-constant err-listing-expired (err u104))
(define-constant err-nft-not-found (err u105))
(define-constant err-quest-not-found (err u106))
(define-constant err-quest-already-completed (err u107))
(define-constant err-insufficient-level (err u108))
(define-constant err-quest-not-active (err u109))

(define-data-var last-token-id uint u0)
(define-data-var quest-counter uint u0)

(define-map token-metadata uint {
    name: (string-ascii 64),
    description: (string-ascii 256),
    image: (string-ascii 256),
    rarity: (string-ascii 16),
    quest-id: uint,
    power: uint
})

(define-map quests uint {
    name: (string-ascii 64),
    description: (string-ascii 256),
    reward-nft-name: (string-ascii 64),
    reward-nft-image: (string-ascii 256),
    reward-rarity: (string-ascii 16),
    reward-power: uint,
    required-level: uint,
    is-active: bool,
    creator: principal
})

(define-map player-stats principal {
    level: uint,
    experience: uint,
    quests-completed: uint
})

(define-map quest-completions {player: principal, quest-id: uint} bool)

(define-map marketplace uint {
    price: uint,
    seller: principal,
    expiry: uint
})

(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
    (ok (some (get image (default-to 
        {name: "", description: "", image: "", rarity: "", quest-id: u0, power: u0}
        (map-get? token-metadata token-id)))))
)

(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? quest-nft token-id))
)

(define-read-only (get-token-metadata (token-id uint))
    (ok (map-get? token-metadata token-id))
)

(define-read-only (get-quest (quest-id uint))
    (ok (map-get? quests quest-id))
)

(define-read-only (get-player-stats (player principal))
    (ok (default-to 
        {level: u1, experience: u0, quests-completed: u0}
        (map-get? player-stats player)))
)

(define-read-only (has-completed-quest (player principal) (quest-id uint))
    (ok (default-to false (map-get? quest-completions {player: player, quest-id: quest-id})))
)

(define-read-only (get-marketplace-listing (token-id uint))
    (ok (map-get? marketplace token-id))
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (asserts! (is-some (nft-get-owner? quest-nft token-id)) err-nft-not-found)
        (nft-transfer? quest-nft token-id sender recipient)
    )
)

(define-public (create-quest 
    (name (string-ascii 64))
    (description (string-ascii 256))
    (reward-nft-name (string-ascii 64))
    (reward-nft-image (string-ascii 256))
    (reward-rarity (string-ascii 16))
    (reward-power uint)
    (required-level uint))
    (let
        ((quest-id (+ (var-get quest-counter) u1)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set quests quest-id {
            name: name,
            description: description,
            reward-nft-name: reward-nft-name,
            reward-nft-image: reward-nft-image,
            reward-rarity: reward-rarity,
            reward-power: reward-power,
            required-level: required-level,
            is-active: true,
            creator: tx-sender
        })
        (var-set quest-counter quest-id)
        (ok quest-id)
    )
)

(define-public (complete-quest (quest-id uint))
    (let
        ((quest (unwrap! (map-get? quests quest-id) err-quest-not-found))
         (player-data (default-to {level: u1, experience: u0, quests-completed: u0} 
                      (map-get? player-stats tx-sender)))
         (new-token-id (+ (var-get last-token-id) u1)))
        (asserts! (get is-active quest) err-quest-not-active)
        (asserts! (>= (get level player-data) (get required-level quest)) err-insufficient-level)
        (asserts! (is-eq false (default-to false 
                   (map-get? quest-completions {player: tx-sender, quest-id: quest-id}))) 
                  err-quest-already-completed)
        
        (try! (nft-mint? quest-nft new-token-id tx-sender))
        
        (map-set token-metadata new-token-id {
            name: (get reward-nft-name quest),
            description: (get description quest),
            image: (get reward-nft-image quest),
            rarity: (get reward-rarity quest),
            quest-id: quest-id,
            power: (get reward-power quest)
        })
        
        (map-set quest-completions {player: tx-sender, quest-id: quest-id} true)
        
        (map-set player-stats tx-sender {
            level: (+ (get level player-data) u1),
            experience: (+ (get experience player-data) (* (get reward-power quest) u10)),
            quests-completed: (+ (get quests-completed player-data) u1)
        })
        
        (var-set last-token-id new-token-id)
        (ok new-token-id)
    )
)

(define-public (list-nft (token-id uint) (price uint) (expiry uint))
    (let
        ((owner (unwrap! (nft-get-owner? quest-nft token-id) err-nft-not-found)))
        (asserts! (is-eq tx-sender owner) err-not-token-owner)
        (map-set marketplace token-id {
            price: price,
            seller: tx-sender,
            expiry: expiry
        })
        (ok true)
    )
)

(define-public (buy-nft (token-id uint))
    (let
        ((listing (unwrap! (map-get? marketplace token-id) err-listing-not-found))
         (seller (get seller listing))
         (price (get price listing)))
        (asserts! (< stacks-block-height (get expiry listing)) err-listing-expired)
        (try! (stx-transfer? price tx-sender seller))
        (try! (nft-transfer? quest-nft token-id seller tx-sender))
        (map-delete marketplace token-id)
        (ok true)
    )
)

(define-public (unlist-nft (token-id uint))
    (let
        ((listing (unwrap! (map-get? marketplace token-id) err-listing-not-found)))
        (asserts! (is-eq tx-sender (get seller listing)) err-not-token-owner)
        (map-delete marketplace token-id)
        (ok true)
    )
)

(define-public (toggle-quest-status (quest-id uint))
    (let
        ((quest (unwrap! (map-get? quests quest-id) err-quest-not-found)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set quests quest-id (merge quest {is-active: (not (get is-active quest))}))
        (ok true)
    )
)

(define-public (gain-experience (amount uint))
    (let
        ((player-data (default-to {level: u1, experience: u0, quests-completed: u0} 
                      (map-get? player-stats tx-sender))))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set player-stats tx-sender 
            (merge player-data {experience: (+ (get experience player-data) amount)}))
        (ok true)
    )
)