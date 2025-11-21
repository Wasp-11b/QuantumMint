;; title: QuantumMint
;; version: 1.0.0
;; summary: Quantum technology protocol providing synthetic exposure to computational breakthroughs
;; description: A decentralized protocol for creating synthetic assets representing exposure to
;;              quantum computing advancements, qubit research, and quantum hardware/software development

;; traits
;;

;; token definitions
(define-fungible-token quantum-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-position-not-found (err u104))
(define-constant err-invalid-price (err u105))
(define-constant err-contract-paused (err u106))

;; Quantum metrics constants
(define-constant metric-qubit-count u1)
(define-constant metric-quantum-volume u2)
(define-constant metric-gate-fidelity u3)
(define-constant metric-coherence-time u4)

;; data vars
(define-data-var contract-paused bool false)
(define-data-var total-positions uint u0)
(define-data-var quantum-index-price uint u1000000) ;; Base price in micro-units
(define-data-var last-price-update uint u0)
(define-data-var protocol-fee-percentage uint u50) ;; 0.5% = 50 basis points

;; data maps
;; Track user positions in quantum synthetic assets
(define-map positions
  { user: principal }
  {
    token-balance: uint,
    average-entry-price: uint,
    last-updated: uint,
    position-id: uint
  }
)

;; Track quantum metrics for index calculation
(define-map quantum-metrics
  { metric-id: uint }
  {
    value: uint,
    weight: uint,
    last-updated: uint
  }
)

;; Track authorized oracle addresses
(define-map authorized-oracles principal bool)

;; Track protocol statistics
(define-map protocol-stats
  { stat-key: (string-ascii 32) }
  { stat-value: uint }
)

;; public functions

;; Initialize quantum metrics with default values
(define-public (initialize-metrics)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set quantum-metrics { metric-id: metric-qubit-count }
      { value: u100, weight: u25, last-updated: stacks-block-height })
    (map-set quantum-metrics { metric-id: metric-quantum-volume }
      { value: u64, weight: u30, last-updated: stacks-block-height })
    (map-set quantum-metrics { metric-id: metric-gate-fidelity }
      { value: u9950, weight: u25, last-updated: stacks-block-height }) ;; 99.50%
    (map-set quantum-metrics { metric-id: metric-coherence-time }
      { value: u500, weight: u20, last-updated: stacks-block-height }) ;; microseconds
    (ok true)
  )
)

;; Mint quantum tokens - creates synthetic exposure
(define-public (mint-quantum-tokens (amount uint))
  (let
    (
      (current-price (var-get quantum-index-price))
      (fee (/ (* amount (var-get protocol-fee-percentage)) u10000))
      (net-amount (- amount fee))
      (current-position (get-position-data tx-sender))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (> amount u0) err-invalid-amount)

    ;; Mint tokens to user
    (try! (ft-mint? quantum-token net-amount tx-sender))

    ;; Update position tracking
    (if (is-some current-position)
      (let
        (
          (pos (unwrap-panic current-position))
          (old-balance (get token-balance pos))
          (old-avg-price (get average-entry-price pos))
          (new-balance (+ old-balance net-amount))
          (new-avg-price (/ (+ (* old-balance old-avg-price) (* net-amount current-price)) new-balance))
        )
        (map-set positions { user: tx-sender }
          {
            token-balance: new-balance,
            average-entry-price: new-avg-price,
            last-updated: stacks-block-height,
            position-id: (get position-id pos)
          }
        )
      )
      ;; Create new position
      (begin
        (map-set positions { user: tx-sender }
          {
            token-balance: net-amount,
            average-entry-price: current-price,
            last-updated: stacks-block-height,
            position-id: (var-get total-positions)
          }
        )
        (var-set total-positions (+ (var-get total-positions) u1))
      )
    )

    ;; Update protocol stats
    (update-stat "total-minted" amount)
    (ok net-amount)
  )
)

;; Burn quantum tokens - exits synthetic position
(define-public (burn-quantum-tokens (amount uint))
  (let
    (
      (current-position (get-position-data tx-sender))
      (user-balance (ft-get-balance quantum-token tx-sender))
    )
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= user-balance amount) err-insufficient-balance)
    (asserts! (is-some current-position) err-position-not-found)

    ;; Burn tokens from user
    (try! (ft-burn? quantum-token amount tx-sender))

    ;; Update position tracking
    (let
      (
        (pos (unwrap-panic current-position))
        (new-balance (- (get token-balance pos) amount))
      )
      (if (is-eq new-balance u0)
        ;; Close position if balance reaches zero
        (map-delete positions { user: tx-sender })
        ;; Update position
        (map-set positions { user: tx-sender }
          {
            token-balance: new-balance,
            average-entry-price: (get average-entry-price pos),
            last-updated: stacks-block-height,
            position-id: (get position-id pos)
          }
        )
      )
    )

    ;; Update protocol stats
    (update-stat "total-burned" amount)
    (ok amount)
  )
)

;; Transfer quantum tokens between users
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (not (var-get contract-paused)) err-contract-paused)
    (asserts! (is-eq tx-sender sender) err-not-authorized)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-transfer? quantum-token amount sender recipient))
    (match memo to-print (print to-print) 0x)
    (ok true)
  )
)

;; Update quantum index price (oracle function)
(define-public (update-quantum-price (new-price uint))
  (begin
    (asserts! (is-authorized-oracle tx-sender) err-not-authorized)
    (asserts! (> new-price u0) err-invalid-price)
    (var-set quantum-index-price new-price)
    (var-set last-price-update stacks-block-height)
    (print { event: "price-updated", price: new-price, block: stacks-block-height })
    (ok true)
  )
)

;; Update specific quantum metric
(define-public (update-quantum-metric (metric-id uint) (new-value uint))
  (begin
    (asserts! (is-authorized-oracle tx-sender) err-not-authorized)
    (asserts! (> new-value u0) err-invalid-amount)
    (match (map-get? quantum-metrics { metric-id: metric-id })
      metric
      (begin
        (map-set quantum-metrics { metric-id: metric-id }
          {
            value: new-value,
            weight: (get weight metric),
            last-updated: stacks-block-height
          }
        )
        (print { event: "metric-updated", metric-id: metric-id, value: new-value })
        (ok true)
      )
      err-invalid-amount
    )
  )
)

;; Admin function to authorize oracle
(define-public (authorize-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-oracles oracle true)
    (ok true)
  )
)

;; Admin function to revoke oracle
(define-public (revoke-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-oracles oracle false)
    (ok true)
  )
)

;; Admin function to pause contract
(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused true)
    (ok true)
  )
)

;; Admin function to unpause contract
(define-public (unpause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused false)
    (ok true)
  )
)

;; Admin function to update protocol fee
(define-public (update-protocol-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u1000) err-invalid-amount) ;; Max 10%
    (var-set protocol-fee-percentage new-fee)
    (ok true)
  )
)

;; read only functions

;; Get token balance for user
(define-read-only (get-balance (user principal))
  (ok (ft-get-balance quantum-token user))
)

;; Get total supply
(define-read-only (get-total-supply)
  (ok (ft-get-supply quantum-token))
)

;; Get current quantum index price
(define-read-only (get-quantum-price)
  (ok (var-get quantum-index-price))
)

;; Get position data for user
(define-read-only (get-position (user principal))
  (ok (map-get? positions { user: user }))
)

;; Get quantum metric by ID
(define-read-only (get-metric (metric-id uint))
  (ok (map-get? quantum-metrics { metric-id: metric-id }))
)

;; Check if address is authorized oracle
(define-read-only (is-oracle (address principal))
  (ok (is-authorized-oracle address))
)

;; Get contract pause status
(define-read-only (is-paused)
  (ok (var-get contract-paused))
)

;; Get protocol fee percentage
(define-read-only (get-protocol-fee)
  (ok (var-get protocol-fee-percentage))
)

;; Get protocol stat by key
(define-read-only (get-protocol-stat (stat-key (string-ascii 32)))
  (ok (map-get? protocol-stats { stat-key: stat-key }))
)

;; Calculate unrealized PnL for a user's position
(define-read-only (calculate-pnl (user principal))
  (let
    (
      (position (map-get? positions { user: user }))
      (current-price (var-get quantum-index-price))
    )
    (match position
      pos
      (let
        (
          (balance (get token-balance pos))
          (entry-price (get average-entry-price pos))
          (current-value (* balance current-price))
          (cost-basis (* balance entry-price))
          (pnl (if (> current-value cost-basis)
                 (- current-value cost-basis)
                 (- cost-basis current-value)))
        )
        (ok {
          unrealized-pnl: pnl,
          is-profit: (> current-value cost-basis),
          current-value: current-value,
          cost-basis: cost-basis
        })
      )
      err-position-not-found
    )
  )
)

;; private functions

;; Check if caller is authorized oracle
(define-private (is-authorized-oracle (caller principal))
  (or
    (is-eq caller contract-owner)
    (default-to false (map-get? authorized-oracles caller))
  )
)

;; Helper to get position data
(define-private (get-position-data (user principal))
  (map-get? positions { user: user })
)

;; Update protocol statistics
(define-private (update-stat (stat-key (string-ascii 32)) (increment uint))
  (let
    (
      (current-stat (default-to { stat-value: u0 } (map-get? protocol-stats { stat-key: stat-key })))
      (new-value (+ (get stat-value current-stat) increment))
    )
    (map-set protocol-stats { stat-key: stat-key } { stat-value: new-value })
    new-value
  )
)

;; Token name and symbol for SIP-010 compliance
(define-read-only (get-name)
  (ok "QuantumMint Synthetic Token")
)

(define-read-only (get-symbol)
  (ok "QMNT")
)

(define-read-only (get-decimals)
  (ok u6)
)

(define-read-only (get-token-uri)
  (ok (some u"https://quantummint.io/token-metadata.json"))
)
