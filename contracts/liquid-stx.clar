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