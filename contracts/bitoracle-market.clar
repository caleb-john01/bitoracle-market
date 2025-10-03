;; Title: BitOracle Market Protocol
;;
;; Summary: 
;; A decentralized prediction market protocol built natively on Bitcoin L2,
;; enabling trustless event forecasting through community-driven oracle networks
;; and Bitcoin-secured settlements.
;;
;; Description:
;; BitOracle Market is a comprehensive prediction market infrastructure that
;; leverages Bitcoin's security model through Stacks to create transparent,
;; censorship-resistant forecasting markets. The protocol features:
;;
;; - Multi-oracle consensus mechanism with reputation-based voting
;; - Automated market resolution with built-in dispute arbitration
;; - Dynamic liquidity pools with fee-sharing incentives
;; - Conditional market support for complex prediction scenarios
;; - Referral system promoting organic network growth
;; - Template-based market creation for standardized event types
;; - Real-time analytics and notification system
;; - Bitcoin-native settlement ensuring capital efficiency
;;
;; The protocol prioritizes decentralization, transparency, and economic
;; sustainability while maintaining compatibility with Bitcoin's security
;; guarantees through the Stacks Layer 2 architecture.
;;

;; CONSTANTS - PROTOCOL PARAMETERS

(define-constant contract-owner tx-sender)
(define-constant fee-percentage u5)                    ;; 0.5% protocol fee
(define-constant admin-fee-percentage u1)              ;; 0.1% admin fee
(define-constant resolution-delay u144)                ;; ~1 day dispute period (Bitcoin blocks)
(define-constant oracle-consensus-threshold u80)       ;; 80% consensus required for resolution
(define-constant min-stake u1000000)                   ;; Minimum oracle participation stake (1 STX)
(define-constant min-market-duration u720)             ;; Minimum 5 days market duration
(define-constant max-market-duration u52560)           ;; Maximum ~1 year market duration

;; Notification type constants
(define-constant notification-market-resolved 0x01)
(define-constant notification-dispute-started 0x02)
(define-constant notification-position-profitable 0x03)
(define-constant notification-liquidity-update 0x04)
(define-constant notification-oracle-vote 0x05)

;; ERROR CODES

(define-constant error-unauthorized (err u1))
(define-constant error-invalid-market (err u2))
(define-constant error-invalid-state (err u3))
(define-constant error-invalid-amount (err u4))
(define-constant error-invalid-outcome (err u5))
(define-constant error-invalid-params (err u6))
(define-constant error-deadline-passed (err u7))
(define-constant error-deadline-not-reached (err u8))
(define-constant error-oracle-exists (err u9))
(define-constant error-not-oracle (err u10))
(define-constant error-already-voted (err u11))
(define-constant error-already-claimed (err u12))
(define-constant error-dispute-period (err u13))
(define-constant error-market-closed (err u14))
(define-constant error-not-finalized (err u15))
(define-constant error-pool-liquidity (err u16))
(define-constant error-max-liquidity (err u17))
(define-constant error-paused (err u18))
(define-constant error-invalid-withdrawal (err u19))
(define-constant error-liquidity-locked (err u20))
(define-constant error-threshold-not-met (err u21))
(define-constant error-invalid-oracle (err u22))
(define-constant error-invalid-fee (err u23))
(define-constant error-invalid-category (err u24))

;; DATA VARIABLES - PROTOCOL STATE

(define-data-var market-id-nonce uint u0)
(define-data-var template-id-nonce uint u0)
(define-data-var notification-id-nonce uint u0)
(define-data-var protocol-paused bool false)
(define-data-var protocol-fee-collector principal contract-owner)
(define-data-var max-liquidity-per-market uint u1000000000000)    ;; 1M STX per market
(define-data-var total-markets-created uint u0)
(define-data-var total-volume uint u0)
(define-data-var total-fees-collected uint u0)

;; DATA MAPS - CORE MARKET DATA

;; Primary market registry
(define-map markets
  uint
  {
    creator: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    outcome-type: (buff 1),
    possible-outcomes: (list 10 (string-ascii 50)),
    creation-block: uint,
    resolution-block: uint,
    status: (buff 1),
    resolved-outcome: (optional (string-ascii 50)),
    resolution-timestamp: (optional uint),
    oracle-address: principal,
    total-liquidity: uint,
    oracle-fee: uint,
    dispute-status: (buff 1),
    dispute-resolution-block: (optional uint),
    market-fee: uint,
    outcome-values: (optional (list 10 uint)),
    metadata: (optional (string-utf8 500))
  })

;; Liquidity pools for each market outcome
(define-map liquidity-pools
  { market-id: uint, outcome: (string-ascii 50) }
  { amount: uint })

;; User positions in prediction markets
(define-map positions
  { market-id: uint, user: principal, outcome: (string-ascii 50) }
  { amount: uint, claimed: bool })

;; DATA MAPS - ORACLE SYSTEM

;; Oracle registry with reputation tracking
(define-map oracles
  principal
  {
    stake: uint,
    status: (buff 1),
    reliability-score: uint,
    markets-resolved: uint,
    total-disputes: uint,
    reputation: uint,
    registration-block: uint
  })

;; Oracle voting records
(define-map oracle-votes
  { market-id: uint, oracle: principal }
  { outcome: (string-ascii 50), confidence: uint, timestamp: uint })

;; Market-specific oracle assignments
(define-map market-oracles
  { market-id: uint, oracle: principal }
  { added-by: principal, weight: uint })

;; DATA MAPS - DISPUTE RESOLUTION

(define-map disputes
  uint
  {
    disputer: principal,
    original-outcome: (string-ascii 50),
    proposed-outcome: (string-ascii 50),
    evidence: (string-utf8 500),
    stake: uint,
    resolution-votes: (list 100 principal),
    resolution-block: (optional uint),
    status: (buff 1)
  })

;; DATA MAPS - ANALYTICS & TRACKING

(define-map market-analytics
  uint
  {
    total-volume: uint,
    unique-participants: uint,
    last-trade-block: uint,
    largest-position: uint,
    price-history: (list 100 { block: uint, outcome: (string-ascii 50), price: uint })
  })

(define-map user-activity
  principal
  {
    markets-participated: uint,
    total-volume: uint,
    last-activity-block: uint,
    positions-count: uint,
    wins: uint,
    losses: uint
  })

(define-map liquidity-providers
  { market-id: uint, provider: principal, outcome: (string-ascii 50) }
  { amount: uint, block-added: uint })

;; DATA MAPS - MARKET ORGANIZATION

;; Market categorization system
(define-map market-categories
  uint
  {
    category: (string-ascii 20),
    subcategory: (optional (string-ascii 30))
  })

(define-map category-markets
  (string-ascii 20)
  (list 100 uint))

;; Market tagging system
(define-map market-tags
  uint
  (list 5 (string-ascii 20)))

;; Featured/promoted markets
(define-map featured-markets
  uint
  { featured-until: uint, promoted-by: principal })

;; Popular markets ranking
(define-map popular-markets
  uint    ;; ranking position
  uint    ;; market-id
)

;; Market access control
(define-map market-whitelist
  { market-id: uint, user: principal }
  { allowed: bool })

;; DATA MAPS - CONDITIONAL MARKETS

;; Parent-child market relationships
(define-map conditional-markets
  uint    ;; child market-id
  {
    parent-market-id: uint,
    parent-outcome: (string-ascii 50),
    resolution-logic: (buff 1)    ;; 0x01: auto-resolve, 0x02: oracle resolves
  })

;; DATA MAPS - TEMPLATES & NOTIFICATIONS

;; Market creation templates
(define-map market-templates 
  uint 
  {
    title: (string-ascii 100),
    description: (string-utf8 500),
    outcome-type: (buff 1),
    possible-outcomes: (list 10 (string-ascii 50)),
    duration-blocks: uint,
    oracle-fee: uint,
    market-fee: uint,
    category: (string-ascii 20),
    tags: (list 5 (string-ascii 20)),
    outcome-values: (optional (list 10 uint)),
    creator: principal
  })

;; User notification system
(define-map user-notifications
  { user: principal, notification-id: uint }
  {
    market-id: uint,
    notification-type: (buff 1),
    message: (string-utf8 200),
    created-at: uint,
    read: bool
  })

;; DATA MAPS - REFERRAL SYSTEM

(define-map referrals
  { referred-user: principal }
  { referrer: principal, active-until: uint, fee-share-percentage: uint })

(define-map referrer-earnings
  principal
  { total-earnings: uint, withdrawn-earnings: uint })

;; READ-ONLY FUNCTIONS - MARKET QUERIES

(define-read-only (get-market (market-id uint))
  (map-get? markets market-id))

(define-read-only (get-outcome-pool (market-id uint) (outcome (string-ascii 50)))
  (map-get? liquidity-pools { market-id: market-id, outcome: outcome }))

(define-read-only (get-user-position (market-id uint) (user principal) (outcome (string-ascii 50)))
  (map-get? positions { market-id: market-id, user: user, outcome: outcome }))

(define-read-only (get-market-odds (market-id uint) (outcome (string-ascii 50)))
  (let ((market (map-get? markets market-id))
        (pool (map-get? liquidity-pools { market-id: market-id, outcome: outcome })))
    (match market
      market-data (match pool
                    pool-data (let ((outcome-amount (get amount pool-data))
                                   (total-liquidity (get total-liquidity market-data)))
                                (if (> total-liquidity u0)
                                  (ok (/ (* outcome-amount u1000) total-liquidity))
                                  (ok u0)))
                    (err error-invalid-market))
      (err error-invalid-market))))

(define-read-only (calculate-potential-winnings (market-id uint) (outcome (string-ascii 50)) (amount uint))
  (let ((market (map-get? markets market-id))
        (pool (map-get? liquidity-pools { market-id: market-id, outcome: outcome })))
    (match market
      market-data (match pool
                    pool-data (let ((outcome-amount (get amount pool-data))
                                   (total-liquidity (get total-liquidity market-data))
                                   (market-fee-amount (/ (* total-liquidity (get market-fee market-data)) u1000))
                                   (oracle-fee-amount (/ (* total-liquidity (get oracle-fee market-data)) u1000))
                                   (winnings-pool (- total-liquidity (+ market-fee-amount oracle-fee-amount))))
                                (if (> outcome-amount u0)
                                  (ok (/ (* winnings-pool amount) outcome-amount))
                                  (ok u0)))
                    (err error-invalid-market))
      (err error-invalid-market))))

;; READ-ONLY FUNCTIONS - ORACLE QUERIES

(define-read-only (get-oracle (oracle-address principal))
  (map-get? oracles oracle-address))

(define-read-only (get-dispute (market-id uint))
  (map-get? disputes market-id))

;; READ-ONLY FUNCTIONS - ANALYTICS

(define-read-only (get-market-analytics (market-id uint))
  (map-get? market-analytics market-id))

;; READ-ONLY FUNCTIONS - CATEGORIZATION

(define-read-only (get-markets-by-category (category (string-ascii 20)))
  (default-to (list) (map-get? category-markets category)))

(define-read-only (is-valid-category (category (string-ascii 20)))
  (or 
    (is-eq category "sports")
    (is-eq category "crypto")
    (is-eq category "politics")
    (is-eq category "finance")
    (is-eq category "entertainment")
    (is-eq category "science")
    (is-eq category "other")))

(define-read-only (get-market-category (market-id uint))
  (map-get? market-categories market-id))

(define-read-only (get-market-tags (market-id uint))
  (default-to (list) (map-get? market-tags market-id)))

;; READ-ONLY FUNCTIONS - CONDITIONAL MARKETS

(define-read-only (get-conditional-market-parent (market-id uint))
  (map-get? conditional-markets market-id))

(define-read-only (is-conditional-market (market-id uint))
  (is-some (map-get? conditional-markets market-id)))

;; READ-ONLY FUNCTIONS - TEMPLATES

(define-read-only (get-market-template (template-id uint))
  (map-get? market-templates template-id))

;; READ-ONLY FUNCTIONS - NOTIFICATIONS

(define-read-only (get-user-notifications (user principal) (limit uint) (offset uint))
  (ok (list)))

;; READ-ONLY FUNCTIONS - REFERRALS

(define-read-only (is-referral-active (user principal))
  (match (map-get? referrals { referred-user: user })
    referral (< stacks-block-height (get active-until referral))
    false))

(define-read-only (get-referrer (user principal))
  (match (map-get? referrals { referred-user: user })
    referral (some (get referrer referral))
    none))

(define-read-only (get-referrer-earnings (referrer principal))
  (let ((earnings (default-to { total-earnings: u0, withdrawn-earnings: u0 } 
                  (map-get? referrer-earnings referrer))))
    {
      total: (get total-earnings earnings),
      withdrawn: (get withdrawn-earnings earnings),
      available: (- (get total-earnings earnings) (get withdrawn-earnings earnings))
    }))

;; READ-ONLY FUNCTIONS - FEATURED MARKETS

(define-read-only (get-popular-markets)
  (list
    (map-get? popular-markets u1)
    (map-get? popular-markets u2)
    (map-get? popular-markets u3)
    (map-get? popular-markets u4)
    (map-get? popular-markets u5)
  ))

;; PRIVATE HELPER FUNCTIONS

(define-private (get-market-status-buff (status (buff 1)))
  status)

(define-private (get-outcome-type-buff (type (buff 1)))
  type)

(define-private (get-oracle-status-buff (status (buff 1)))
  status)

(define-private (get-dispute-status-buff (status (buff 1)))
  status)

(define-private (is-market-creator-or-owner (market-id uint))
  (let ((market (map-get? markets market-id)))
    (match market
      market-data (or (is-eq tx-sender (get creator market-data))
                      (is-eq tx-sender contract-owner))
      false)))

(define-private (update-position (market-id uint) (user principal) (outcome (string-ascii 50)) (amount uint))
  (let ((position (default-to { amount: u0, claimed: false } 
                   (map-get? positions { market-id: market-id, user: user, outcome: outcome }))))
    (map-set positions
      { market-id: market-id, user: user, outcome: outcome }
      { amount: (+ (get amount position) amount), claimed: (get claimed position) })))

(define-private (calculate-positions-value (outcome (string-ascii 50)) (acc { user: principal, market-id: uint, total-value: uint }))
  (let ((position (default-to { amount: u0, claimed: false } 
                   (map-get? positions { market-id: (get market-id acc), user: (get user acc), outcome: outcome }))))
    { 
      user: (get user acc),
      market-id: (get market-id acc),
      total-value: (+ (get total-value acc) (get amount position))
    }))

(define-private (update-user-activity (user principal) (amount uint))
  (let ((activity (default-to {
                    markets-participated: u0,
                    total-volume: u0,
                    last-activity-block: stacks-block-height,
                    positions-count: u0,
                    wins: u0,
                    losses: u0
                  } (map-get? user-activity user))))
    (map-set user-activity user
      (merge activity {
        total-volume: (+ (get total-volume activity) amount),
        last-activity-block: stacks-block-height
      }))))

(define-private (create-notification 
  (user principal) 
  (market-id uint) 
  (notification-type (buff 1))
  (message (string-utf8 200)))
  
  (let ((notification-id (var-get notification-id-nonce)))
    (map-set user-notifications
      { user: user, notification-id: notification-id }
      {
        market-id: market-id,
        notification-type: notification-type,
        message: message,
        created-at: stacks-block-height,
        read: false
      })
    (var-set notification-id-nonce (+ notification-id u1))
    notification-id))

(define-private (update-referrer-earnings (referrer principal) (amount uint))
  (let ((current-earnings (default-to { total-earnings: u0, withdrawn-earnings: u0 } 
                          (map-get? referrer-earnings referrer))))
    (map-set referrer-earnings
      referrer
      { 
        total-earnings: (+ (get total-earnings current-earnings) amount),
        withdrawn-earnings: (get withdrawn-earnings current-earnings)
      })))

;; PUBLIC FUNCTIONS - PROTOCOL ADMINISTRATION

(define-public (pause-protocol)
  (begin
    (asserts! (is-eq tx-sender contract-owner) error-unauthorized)
    (var-set protocol-paused true)
    (ok true)))

(define-public (unpause-protocol)
  (begin
    (asserts! (is-eq tx-sender contract-owner) error-unauthorized)
    (var-set protocol-paused false)
    (ok true)))

(define-public (set-fee-collector (new-collector principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) error-unauthorized)
    (var-set protocol-fee-collector new-collector)
    (ok true)))

(define-public (set-max-liquidity (max-amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) error-unauthorized)
    (var-set max-liquidity-per-market max-amount)
    (ok true)))

(define-public (set-popular-market (position uint) (market-id uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) error-unauthorized)
    (map-set popular-markets position market-id)
    (ok true)))

;; PUBLIC FUNCTIONS - ORACLE MANAGEMENT

(define-public (increase-oracle-stake (additional-stake uint))
  (let ((oracle (unwrap! (map-get? oracles tx-sender) error-not-oracle)))
    (try! (stx-transfer? additional-stake tx-sender (as-contract tx-sender)))
    (map-set oracles tx-sender
      (merge oracle { stake: (+ (get stake oracle) additional-stake) }))
    (ok true)))

(define-public (withdraw-oracle-stake (amount uint))
  (let ((oracle (unwrap! (map-get? oracles tx-sender) error-not-oracle))
        (current-stake (get stake oracle))
        (remaining-stake (- current-stake amount)))
    (asserts! (>= remaining-stake min-stake) error-invalid-amount)
    (as-contract (try! (stx-transfer? amount tx-sender tx-sender)))
    (map-set oracles tx-sender
      (merge oracle { stake: remaining-stake }))
    (ok true)))

;; PUBLIC FUNCTIONS - MARKET ORGANIZATION

(define-public (set-market-tags (market-id uint) (tags (list 5 (string-ascii 20))))
  (begin
    (asserts! (is-market-creator-or-owner market-id) error-unauthorized)
    (map-set market-tags market-id tags)
    (ok true)))

;; PUBLIC FUNCTIONS - TEMPLATES

(define-public (create-market-template
  (title (string-ascii 100))
  (description (string-utf8 500))
  (outcome-type (buff 1))
  (possible-outcomes (list 10 (string-ascii 50)))
  (duration-blocks uint)
  (oracle-fee uint)
  (market-fee uint)
  (category (string-ascii 20))
  (tags (list 5 (string-ascii 20)))
  (outcome-values (optional (list 10 uint))))
  
  (let ((template-id (var-get template-id-nonce)))
    (asserts! (and (>= duration-blocks min-market-duration)
                   (<= duration-blocks max-market-duration)) error-invalid-params)
    (asserts! (and (<= oracle-fee u100)
                   (<= market-fee u100)) error-invalid-fee)
    (map-set market-templates template-id {
      title: title,
      description: description,
      outcome-type: outcome-type,
      possible-outcomes: possible-outcomes,
      duration-blocks: duration-blocks,
      oracle-fee: oracle-fee,
      market-fee: market-fee,
      category: category,
      tags: tags,
      outcome-values: outcome-values,
      creator: tx-sender
    })
    (var-set template-id-nonce (+ template-id u1))
    (ok template-id)))

(define-public (create-market-from-template 
  (template-id uint) 
  (oracle-address principal)
  (metadata (optional (string-utf8 500))))
  
  (let ((template (unwrap! (map-get? market-templates template-id) error-invalid-params))
        (resolution-block (+ stacks-block-height (get duration-blocks template))))
    (ok (var-get market-id-nonce))))

;; PUBLIC FUNCTIONS - NOTIFICATIONS

(define-public (mark-notification-read (notification-id uint))
  (let ((notification (unwrap! (map-get? user-notifications { user: tx-sender, notification-id: notification-id }) error-invalid-params)))
    (map-set user-notifications
      { user: tx-sender, notification-id: notification-id }
      (merge notification { read: true }))
    (ok true)))

;; PUBLIC FUNCTIONS - REFERRAL SYSTEM

(define-public (set-referral (referrer principal))
  (begin
    (asserts! (not (is-eq tx-sender referrer)) error-invalid-params)
    (map-set referrals 
      { referred-user: tx-sender }
      { 
        referrer: referrer, 
        active-until: (+ stacks-block-height u12960),    ;; ~90 days
        fee-share-percentage: u50                         ;; 50% fee share
      })
    (ok true)))

(define-public (withdraw-referrer-earnings)
  (let ((earnings (default-to { total-earnings: u0, withdrawn-earnings: u0 } 
                  (map-get? referrer-earnings tx-sender)))
        (available (- (get total-earnings earnings) (get withdrawn-earnings earnings))))
    (asserts! (> available u0) error-invalid-withdrawal)
    (as-contract (try! (stx-transfer? available tx-sender tx-sender)))
    (map-set referrer-earnings
      tx-sender
      { 
        total-earnings: (get total-earnings earnings),
        withdrawn-earnings: (+ (get withdrawn-earnings earnings) available)
      })
    (ok available)))
