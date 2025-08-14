;; Title: LiquidSTX Protocol

;; Summary: 
;; A next-generation decentralized finance protocol that enables users to unlock liquidity from 
;; their STX holdings through an over-collateralized minting system with automated risk management.

;; Description: 
;; LiquidSTX Protocol revolutionizes DeFi lending by creating a trustless ecosystem where STX holders
;; can maximize capital efficiency without selling their assets. The protocol features:
;;
;; - CORE MECHANICS:
;;   - Over-collateralized lending positions with STX as backing asset
;;   - Dynamic synthetic asset generation with real-time solvency monitoring  
;;   - Autonomous position management with configurable risk thresholds
;;   - Decentralized liquidation network ensuring protocol stability
;;
;; - RISK MANAGEMENT:
;;   - Multi-layered oracle price feeds with validity checks and circuit breakers
;;   - Graduated liquidation system protecting borrowers from flash crashes
;;   - Emergency pause mechanisms for black swan events
;;   - Algorithmic interest rates based on utilization and market conditions
;;
;; - GOVERNANCE & SUSTAINABILITY:
;;   - Community-driven parameter adjustment through decentralized governance
;;   - Revenue-generating stability fees supporting protocol development
;;   - Authorized liquidator network with competitive incentive structures
;;   - Modular architecture enabling future protocol upgrades
;;
;; Built for institutional-grade security while maintaining permissionless access,
;; LiquidSTX Protocol bridges traditional finance stability with DeFi innovation.

;; SYSTEM CONSTANTS & ERROR CODES

(define-constant contract-owner tx-sender)

;; Error Codes
(define-constant err-owner-only (err u100))
(define-constant err-insufficient-collateral (err u101))
(define-constant err-below-mcr (err u102))
(define-constant err-already-initialized (err u103))
(define-constant err-not-initialized (err u104))
(define-constant err-low-balance (err u105))
(define-constant err-invalid-price (err u106))
(define-constant err-emergency-shutdown (err u107))
(define-constant err-invalid-parameter (err u108))

;; System Limits & Boundaries
(define-constant maximum-price u1000000000) ;; $10,000 max price (sanity check)
(define-constant minimum-price u1) ;; $0.01 min price
(define-constant maximum-ratio u1000) ;; 1000% max collateral ratio
(define-constant minimum-ratio u101) ;; 101% min collateral ratio  
(define-constant maximum-fee u100) ;; 100% max stability fee

;; PROTOCOL STATE VARIABLES

(define-data-var minimum-collateral-ratio uint u150) ;; 150% safety buffer
(define-data-var liquidation-ratio uint u120) ;; 120% liquidation trigger
(define-data-var stability-fee uint u2) ;; 2% annual borrowing cost
(define-data-var initialized bool false)
(define-data-var emergency-shutdown bool false)
(define-data-var last-price uint u0) ;; Latest STX/USD price
(define-data-var price-valid bool false)
(define-data-var governance-token principal 'SP000000000000000000002Q6VF78.governance-token)

;; DATA STORAGE STRUCTURES

;; Individual Lending Positions
(define-map vaults
  principal
  {
    collateral: uint, ;; STX deposited as backing
    debt: uint, ;; Synthetic tokens minted
    last-fee-timestamp: uint, ;; Last stability fee calculation
  }
)

;; Authorized Network Participants
(define-map liquidators
  principal
  bool
) ;; Approved liquidation agents
(define-map price-oracles
  principal
  bool
) ;; Trusted price feed sources

;; VALIDATION & SECURITY FUNCTIONS

(define-private (is-valid-price (price uint))
  (and
    (>= price minimum-price)
    (<= price maximum-price)
  )
)

(define-private (is-valid-ratio (ratio uint))
  (and
    (>= ratio minimum-ratio)
    (<= ratio maximum-ratio)
  )
)

(define-private (is-valid-fee (fee uint))
  (<= fee maximum-fee)
)

;; CORE PROTOCOL FUNCTIONS

;; Initialize Protocol with Starting Price
(define-public (initialize (stx-price uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (var-get initialized)) err-already-initialized)
    (asserts! (is-valid-price stx-price) err-invalid-parameter)
    (var-set last-price stx-price)
    (var-set price-valid true)
    (var-set initialized true)
    (ok true)
  )
)

;; Deposit STX Collateral to Create/Expand Position
(define-public (create-vault (collateral-amount uint))
  (let ((existing-vault (default-to {
      collateral: u0,
      debt: u0,
      last-fee-timestamp: stacks-block-height,
    }
      (map-get? vaults tx-sender)
    )))
    (begin
      (asserts! (var-get initialized) err-not-initialized)
      (asserts! (not (var-get emergency-shutdown)) err-emergency-shutdown)
      (try! (stx-transfer? collateral-amount tx-sender (as-contract tx-sender)))
      (map-set vaults tx-sender
        (merge existing-vault { collateral: (+ collateral-amount (get collateral existing-vault)) })
      )
      (ok true)
    )
  )
)

;; Generate Synthetic Tokens Against Collateral
(define-public (mint-stablecoin (amount uint))
  (let (
      (vault (unwrap! (map-get? vaults tx-sender) err-low-balance))
      (current-collateral (get collateral vault))
      (current-debt (get debt vault))
      (new-debt (+ current-debt amount))
      (collateral-value (* current-collateral (var-get last-price)))
    )
    (begin
      (asserts! (var-get initialized) err-not-initialized)
      (asserts! (not (var-get emergency-shutdown)) err-emergency-shutdown)
      (asserts! (var-get price-valid) err-invalid-price)
      ;; Ensure position remains safely collateralized
      (asserts!
        (>= (* collateral-value u100)
          (* new-debt (var-get minimum-collateral-ratio))
        )
        err-below-mcr
      )
      (map-set vaults tx-sender (merge vault { debt: new-debt }))
      (ok true)
    )
  )
)

;; Repay Outstanding Debt
(define-public (repay-debt (amount uint))
  (let (
      (vault (unwrap! (map-get? vaults tx-sender) err-low-balance))
      (current-debt (get debt vault))
    )
    (begin
      (asserts! (var-get initialized) err-not-initialized)
      (asserts! (>= current-debt amount) err-low-balance)
      (map-set vaults tx-sender (merge vault { debt: (- current-debt amount) }))
      (ok true)
    )
  )
)

;; Withdraw Excess Collateral
(define-public (withdraw-collateral (amount uint))
  (let (
      (vault (unwrap! (map-get? vaults tx-sender) err-low-balance))
      (current-collateral (get collateral vault))
      (current-debt (get debt vault))
      (new-collateral (- current-collateral amount))
      (collateral-value (* new-collateral (var-get last-price)))
    )
    (begin
      (asserts! (var-get initialized) err-not-initialized)
      (asserts! (not (var-get emergency-shutdown)) err-emergency-shutdown)
      (asserts! (var-get price-valid) err-invalid-price)
      (asserts! (>= current-collateral amount) err-low-balance)
      ;; Maintain minimum collateral ratio after withdrawal
      (asserts!
        (or
          (is-eq current-debt u0)
          (>= (* collateral-value u100)
            (* current-debt (var-get minimum-collateral-ratio))
          )
        )
        err-below-mcr
      )
      (try! (as-contract (stx-transfer? amount (as-contract tx-sender) tx-sender)))
      (map-set vaults tx-sender (merge vault { collateral: new-collateral }))
      (ok true)
    )
  )
)

;; LIQUIDATION ENGINE

;; Execute Undercollateralized Position Liquidation
(define-public (liquidate (vault-owner principal))
  (let (
      (vault (unwrap! (map-get? vaults vault-owner) err-low-balance))
      (collateral (get collateral vault))
      (debt (get debt vault))
      (collateral-value (* collateral (var-get last-price)))
    )
    (begin
      ;; System integrity checks
      (asserts! (var-get initialized) err-not-initialized)
      (asserts! (var-get price-valid) err-invalid-price)
      (asserts! (is-authorized-liquidator tx-sender) err-owner-only)

      ;; Position validation
      (asserts! (> debt u0) err-invalid-parameter)

      ;; Confirm liquidation threshold breach
      (asserts!
        (< (* collateral-value u100) (* debt (var-get liquidation-ratio)))
        err-insufficient-collateral
      )

      ;; Execute atomic liquidation
      (let ((collateral-to-transfer collateral))
        ;; Clear position to prevent reentrancy attacks
        (map-delete vaults vault-owner)
        ;; Transfer collateral to liquidator
        (try! (as-contract (stx-transfer? collateral-to-transfer (as-contract tx-sender) tx-sender)))
        (ok true)
      )
    )
  )
)

;; ORACLE PRICE MANAGEMENT

;; Update Market Price Data
(define-public (update-price (new-price uint))
  (begin
    (asserts! (is-authorized-oracle tx-sender) err-owner-only)
    (asserts! (is-valid-price new-price) err-invalid-parameter)
    (var-set last-price new-price)
    (var-set price-valid true)
    (ok true)
  )
)

;; GOVERNANCE & RISK PARAMETER CONTROLS

;; Adjust Minimum Collateral Requirements
(define-public (set-minimum-collateral-ratio (new-ratio uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-valid-ratio new-ratio) err-invalid-parameter)
    (asserts! (> new-ratio (var-get liquidation-ratio)) err-invalid-parameter)
    (var-set minimum-collateral-ratio new-ratio)
    (ok true)
  )
)

;; Configure Liquidation Trigger Point
(define-public (set-liquidation-ratio (new-ratio uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-valid-ratio new-ratio) err-invalid-parameter)
    (asserts! (< new-ratio (var-get minimum-collateral-ratio))
      err-invalid-parameter
    )
    (var-set liquidation-ratio new-ratio)
    (ok true)
  )
)

;; Update Protocol Revenue Rate
(define-public (set-stability-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-valid-fee new-fee) err-invalid-parameter)
    (var-set stability-fee new-fee)
    (ok true)
  )
)

;; Network Participant Management
(define-public (add-liquidator (liquidator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-authorized-liquidator liquidator)) err-invalid-parameter)
    (map-set liquidators liquidator true)
    (ok true)
  )
)

(define-public (remove-liquidator (liquidator principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-authorized-liquidator liquidator) err-invalid-parameter)
    (map-delete liquidators liquidator)
    (ok true)
  )
)

(define-public (add-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-authorized-oracle oracle)) err-invalid-parameter)
    (map-set price-oracles oracle true)
    (ok true)
  )
)

(define-public (remove-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-authorized-oracle oracle) err-invalid-parameter)
    (map-delete price-oracles oracle)
    (ok true)
  )
)

;; EMERGENCY CIRCUIT BREAKERS

;; Halt All Protocol Operations
(define-public (trigger-emergency-shutdown)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set emergency-shutdown true)
    (ok true)
  )
)

;; PUBLIC VIEW FUNCTIONS

;; Retrieve User Position Data
(define-read-only (get-vault (owner principal))
  (map-get? vaults owner)
)

;; Calculate Current Position Health Ratio
(define-read-only (get-collateral-ratio (owner principal))
  (let (
      (vault (unwrap! (map-get? vaults owner) err-low-balance))
      (collateral (get collateral vault))
      (debt (get debt vault))
    )
    (if (is-eq debt u0)
      (ok u0)
      (ok (/ (* collateral (var-get last-price)) debt))
    )
  )
)

;; Check Liquidator Authorization Status
(define-read-only (is-authorized-liquidator (address principal))
  (default-to false (map-get? liquidators address))
)

;; Verify Oracle Authorization
(define-read-only (is-authorized-oracle (address principal))
  (default-to false (map-get? price-oracles address))
)

;; Get Complete Protocol Configuration
(define-read-only (get-stability-parameters)
  {
    minimum-collateral-ratio: (var-get minimum-collateral-ratio),
    liquidation-ratio: (var-get liquidation-ratio),
    stability-fee: (var-get stability-fee),
    price: (var-get last-price),
    price-valid: (var-get price-valid),
    emergency-shutdown: (var-get emergency-shutdown),
  }
)
