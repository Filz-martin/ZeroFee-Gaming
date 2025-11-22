;; ZeroFee Gaming Contract
;; Players can play games without paying gas fees upfront

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u100))
(define-constant err-invalid-game (err u101))
(define-constant err-insufficient-rewards (err u102))
(define-constant err-already-claimed (err u103))
(define-constant err-game-not-active (err u104))

;; Data Variables
(define-data-var game-counter uint u0)
(define-data-var total-rewards-pool uint u0)

;; Data Maps
(define-map games
    uint
    {
        name: (string-ascii 50),
        creator: principal,
        reward-per-win: uint,
        active: bool
    }
)

(define-map player-stats
    { player: principal, game-id: uint }
    {
        moves: uint,
        wins: uint,
        last-claim: uint
    }
)

(define-map player-rewards
    principal
    uint
)

;; Read-only functions

(define-read-only (get-game (game-id uint))
    (map-get? games game-id)
)

(define-read-only (get-player-stats (player principal) (game-id uint))
    (map-get? player-stats { player: player, game-id: game-id })
)

(define-read-only (get-player-rewards (player principal))
    (default-to u0 (map-get? player-rewards player))
)

(define-read-only (get-total-rewards-pool)
    (ok (var-get total-rewards-pool))
)

;; Public functions

;; Create a new game
(define-public (create-game (name (string-ascii 50)) (reward-per-win uint))
    (let
        (
            (game-id (+ (var-get game-counter) u1))
        )
        (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
        (map-set games game-id
            {
                name: name,
                creator: tx-sender,
                reward-per-win: reward-per-win,
                active: true
            }
        )
        (var-set game-counter game-id)
        (ok game-id)
    )
)

;; Player makes a move (no gas fee required from player)
(define-public (make-move (game-id uint))
    (let
        (
            (game (unwrap! (map-get? games game-id) err-invalid-game))
            (current-stats (default-to 
                { moves: u0, wins: u0, last-claim: u0 }
                (map-get? player-stats { player: tx-sender, game-id: game-id })
            ))
        )
        (asserts! (get active game) err-game-not-active)
        (map-set player-stats 
            { player: tx-sender, game-id: game-id }
            {
                moves: (+ (get moves current-stats) u1),
                wins: (get wins current-stats),
                last-claim: (get last-claim current-stats)
            }
        )
        (ok true)
    )
)

;; Player records a win (gasless)
(define-public (record-win (game-id uint))
    (let
        (
            (game (unwrap! (map-get? games game-id) err-invalid-game))
            (current-stats (default-to 
                { moves: u0, wins: u0, last-claim: u0 }
                (map-get? player-stats { player: tx-sender, game-id: game-id })
            ))
            (reward-amount (get reward-per-win game))
            (current-rewards (default-to u0 (map-get? player-rewards tx-sender)))
        )
        (asserts! (get active game) err-game-not-active)
        (map-set player-stats 
            { player: tx-sender, game-id: game-id }
            {
                moves: (get moves current-stats),
                wins: (+ (get wins current-stats) u1),
                last-claim: (get last-claim current-stats)
            }
        )
        (map-set player-rewards tx-sender (+ current-rewards reward-amount))
        (ok true)
    )
)

;; Claim accumulated rewards
(define-public (claim-rewards)
    (let
        (
            (reward-amount (default-to u0 (map-get? player-rewards tx-sender)))
        )
        (asserts! (> reward-amount u0) err-insufficient-rewards)
        (asserts! (<= reward-amount (var-get total-rewards-pool)) err-insufficient-rewards)
        (try! (as-contract (stx-transfer? reward-amount tx-sender tx-sender)))
        (map-set player-rewards tx-sender u0)
        (var-set total-rewards-pool (- (var-get total-rewards-pool) reward-amount))
        (ok reward-amount)
    )
)

;; Fund the rewards pool (only owner)
(define-public (fund-rewards-pool (amount uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (var-set total-rewards-pool (+ (var-get total-rewards-pool) amount))
        (ok true)
    )
)

;; Toggle game active status (only owner)
(define-public (toggle-game-status (game-id uint))
    (let
        (
            (game (unwrap! (map-get? games game-id) err-invalid-game))
        )
        (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
        (map-set games game-id
            (merge game { active: (not (get active game)) })
        )
        (ok true)
    )
)