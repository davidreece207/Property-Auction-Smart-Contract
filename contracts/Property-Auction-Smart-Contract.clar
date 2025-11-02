(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-property-not-found (err u101))
(define-constant err-auction-not-active (err u102))
(define-constant err-bid-too-low (err u103))
(define-constant err-auction-ended (err u104))
(define-constant err-not-highest-bidder (err u105))
(define-constant err-transfer-failed (err u106))
(define-constant err-property-already-exists (err u107))
(define-constant err-auction-still-active (err u108))
(define-constant err-no-bids (err u109))
(define-constant err-insufficient-funds (err u110))
(define-constant err-invalid-valuator (err u111))
(define-constant err-valuation-exists (err u112))
(define-constant err-invalid-confidence (err u113))
(define-constant err-valuator-not-registered (err u114))
(define-constant err-invalid-comparable (err u115))
(define-constant err-buy-now-not-set (err u116))

(define-map properties
    { property-id: uint }
    {
        owner: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        starting-price: uint,
        is-active: bool,
    }
)

(define-map auctions
    { property-id: uint }
    {
        seller: principal,
        highest-bidder: (optional principal),
        highest-bid: uint,
        end-block: uint,
        is-active: bool,
        reserve-price: uint,
        buy-now-price: (optional uint),
    }
)

(define-map bids
    {
        property-id: uint,
        bidder: principal,
    }
    {
        amount: uint,
        block-height: uint,
    }
)

(define-map user-balances
    { user: principal }
    { balance: uint }
)

(define-map auction-stats
    { property-id: uint }
    {
        total-bids: uint,
        unique-bidders: uint,
        average-increment: uint,
        duration-blocks: uint,
        final-outcome: (string-ascii 20),
    }
)

(define-map auction-history
    {
        property-id: uint,
        bid-sequence: uint,
    }
    {
        bidder: principal,
        amount: uint,
        block-height: uint,
        increment-amount: uint,
    }
)

;; Property Valuation System - Independent feature
(define-map property-valuations
    { property-id: uint }
    {
        market-value: uint,
        assessed-value: uint,
        valuation-date: uint,
        valuator: principal,
        confidence-score: uint,
        comparable-sales-count: uint,
        market-trend: (string-ascii 20),
        valuation-notes: (string-ascii 200),
    }
)

(define-map valuator-credentials
    { valuator: principal }
    {
        license-number: (string-ascii 50),
        certification-level: uint,
        total-valuations: uint,
        accuracy-rating: uint,
        specialization: (string-ascii 100),
        active-status: bool,
    }
)

(define-map property-comparables
    {
        property-id: uint,
        comparable-id: uint,
    }
    {
        comparable-address: (string-ascii 100),
        sale-price: uint,
        sale-date: uint,
        property-size: uint,
        similarity-score: uint,
    }
)

(define-data-var next-property-id uint u1)
(define-data-var total-properties uint u0)
(define-data-var total-active-auctions uint u0)
(define-data-var total-valuations uint u0)
(define-data-var total-registered-valuators uint u0)

(define-read-only (get-property (property-id uint))
    (map-get? properties { property-id: property-id })
)

(define-read-only (get-auction (property-id uint))
    (map-get? auctions { property-id: property-id })
)

(define-read-only (get-bid
        (property-id uint)
        (bidder principal)
    )
    (map-get? bids {
        property-id: property-id,
        bidder: bidder,
    })
)

(define-read-only (get-user-balance (user principal))
    (default-to u0 (get balance (map-get? user-balances { user: user })))
)

(define-read-only (get-next-property-id)
    (var-get next-property-id)
)

(define-read-only (get-total-properties)
    (var-get total-properties)
)

(define-read-only (get-total-active-auctions)
    (var-get total-active-auctions)
)

(define-read-only (is-auction-ended (property-id uint))
    (match (get-auction property-id)
        auction (>= stacks-block-height (get end-block auction))
        true
    )
)

(define-read-only (get-current-block-height)
    stacks-block-height
)

(define-read-only (get-auction-stats (property-id uint))
    (map-get? auction-stats { property-id: property-id })
)

(define-read-only (get-auction-history-entry
        (property-id uint)
        (bid-sequence uint)
    )
    (map-get? auction-history {
        property-id: property-id,
        bid-sequence: bid-sequence,
    })
)

(define-read-only (get-auction-performance (property-id uint))
    (let ((stats (get-auction-stats property-id)))
        (match stats
            auction-data (some {
                total-bids: (get total-bids auction-data),
                unique-bidders: (get unique-bidders auction-data),
                average-increment: (get average-increment auction-data),
                participation-rate: (if (> (get duration-blocks auction-data) u0)
                    (/ (get total-bids auction-data)
                        (get duration-blocks auction-data)
                    )
                    u0
                ),
                outcome: (get final-outcome auction-data),
            })
            none
        )
    )
)

;; Property Valuation System Read-Only Functions
(define-read-only (get-property-valuation (property-id uint))
    (map-get? property-valuations { property-id: property-id })
)

(define-read-only (get-valuator-credentials (valuator principal))
    (map-get? valuator-credentials { valuator: valuator })
)

(define-read-only (get-property-comparable
        (property-id uint)
        (comparable-id uint)
    )
    (map-get? property-comparables {
        property-id: property-id,
        comparable-id: comparable-id,
    })
)

(define-read-only (get-total-valuations)
    (var-get total-valuations)
)

(define-read-only (get-total-registered-valuators)
    (var-get total-registered-valuators)
)

(define-read-only (is-valuator-registered (valuator principal))
    (match (get-valuator-credentials valuator)
        credentials (get active-status credentials)
        false
    )
)

(define-read-only (get-market-analysis (property-id uint))
    (match (get-property-valuation property-id)
        valuation (some {
            market-value: (get market-value valuation),
            assessed-value: (get assessed-value valuation),
            value-confidence: (get confidence-score valuation),
            market-trend: (get market-trend valuation),
            comparable-count: (get comparable-sales-count valuation),
            valuation-age: (if (> stacks-block-height (get valuation-date valuation))
                (- stacks-block-height (get valuation-date valuation))
                u0
            ),
        })
        none
    )
)

(define-public (register-property
        (title (string-ascii 100))
        (description (string-ascii 500))
        (starting-price uint)
    )
    (let ((property-id (var-get next-property-id)))
        (asserts! (> starting-price u0) err-bid-too-low)
        (asserts! (is-none (get-property property-id))
            err-property-already-exists
        )

        (map-set properties { property-id: property-id } {
            owner: tx-sender,
            title: title,
            description: description,
            starting-price: starting-price,
            is-active: true,
        })

        (var-set next-property-id (+ property-id u1))
        (var-set total-properties (+ (var-get total-properties) u1))

        (ok property-id)
    )
)

(define-public (start-auction
        (property-id uint)
        (duration-blocks uint)
        (reserve-price uint)
    )
    (let (
            (property (unwrap! (get-property property-id) err-property-not-found))
            (end-block (+ stacks-block-height duration-blocks))
        )
        (asserts! (is-eq tx-sender (get owner property)) err-owner-only)
        (asserts! (get is-active property) err-auction-not-active)
        (asserts! (> duration-blocks u0) err-bid-too-low)
        (asserts! (>= reserve-price (get starting-price property))
            err-bid-too-low
        )
        (asserts! (is-none (get-auction property-id)) err-property-already-exists)

        (map-set auctions { property-id: property-id } {
            seller: tx-sender,
            highest-bidder: none,
            highest-bid: u0,
            end-block: end-block,
            is-active: true,
            reserve-price: reserve-price,
            buy-now-price: none,
        })

        (map-set auction-stats { property-id: property-id } {
            total-bids: u0,
            unique-bidders: u0,
            average-increment: u0,
            duration-blocks: duration-blocks,
            final-outcome: "ongoing",
        })

        (var-set total-active-auctions (+ (var-get total-active-auctions) u1))

        (ok end-block)
    )
)

(define-public (place-bid
        (property-id uint)
        (bid-amount uint)
    )
    (let (
            (auction (unwrap! (get-auction property-id) err-property-not-found))
            (current-balance (get-user-balance tx-sender))
            (previous-bid (get-bid property-id tx-sender))
            (current-stats (default-to {
                total-bids: u0,
                unique-bidders: u0,
                average-increment: u0,
                duration-blocks: u0,
                final-outcome: "ongoing",
            }
                (get-auction-stats property-id)
            ))
            (increment-amount (if (> (get highest-bid auction) u0)
                (- bid-amount (get highest-bid auction))
                (- bid-amount (get reserve-price auction))
            ))
            (is-new-bidder (is-none previous-bid))
            (new-total-bids (+ (get total-bids current-stats) u1))
            (new-unique-bidders (if is-new-bidder
                (+ (get unique-bidders current-stats) u1)
                (get unique-bidders current-stats)
            ))
        )
        (asserts! (get is-active auction) err-auction-not-active)
        (asserts! (< stacks-block-height (get end-block auction))
            err-auction-ended
        )
        (asserts! (> bid-amount (get highest-bid auction)) err-bid-too-low)
        (asserts! (>= bid-amount (get reserve-price auction)) err-bid-too-low)

        (match previous-bid
            prev-bid (begin
                (asserts!
                    (>= (+ current-balance (get amount prev-bid)) bid-amount)
                    err-insufficient-funds
                )
                (map-set user-balances { user: tx-sender } { balance: (- (+ current-balance (get amount prev-bid)) bid-amount) })
            )
            (begin
                (asserts! (>= current-balance bid-amount) err-insufficient-funds)
                (map-set user-balances { user: tx-sender } { balance: (- current-balance bid-amount) })
            )
        )

        (match (get highest-bidder auction)
            previous-highest (map-set user-balances { user: previous-highest } { balance: (+ (get-user-balance previous-highest) (get highest-bid auction)) })
            true
        )

        (map-set auctions { property-id: property-id }
            (merge auction {
                highest-bidder: (some tx-sender),
                highest-bid: bid-amount,
            })
        )

        (map-set bids {
            property-id: property-id,
            bidder: tx-sender,
        } {
            amount: bid-amount,
            block-height: stacks-block-height,
        })

        (map-set auction-history {
            property-id: property-id,
            bid-sequence: new-total-bids,
        } {
            bidder: tx-sender,
            amount: bid-amount,
            block-height: stacks-block-height,
            increment-amount: increment-amount,
        })

        (map-set auction-stats { property-id: property-id }
            (merge current-stats {
                total-bids: new-total-bids,
                unique-bidders: new-unique-bidders,
                average-increment: (if (> new-total-bids u0)
                    (/
                        (+
                            (* (get average-increment current-stats)
                                (- new-total-bids u1)
                            )
                            increment-amount
                        )
                        new-total-bids
                    )
                    u0
                ),
            })
        )

        (ok bid-amount)
    )
)

(define-public (end-auction (property-id uint))
    (let (
            (auction (unwrap! (get-auction property-id) err-property-not-found))
            (property (unwrap! (get-property property-id) err-property-not-found))
        )
        (asserts! (get is-active auction) err-auction-not-active)
        (asserts! (>= stacks-block-height (get end-block auction))
            err-auction-still-active
        )

        (map-set auctions { property-id: property-id }
            (merge auction { is-active: false })
        )

        (var-set total-active-auctions (- (var-get total-active-auctions) u1))

        (match (get highest-bidder auction)
            winner (begin
                (map-set properties { property-id: property-id }
                    (merge property {
                        owner: winner,
                        is-active: false,
                    })
                )

                (map-set user-balances { user: (get seller auction) } { balance: (+ (get-user-balance (get seller auction))
                    (get highest-bid auction)
                ) }
                )

                (let ((current-stats (default-to {
                        total-bids: u0,
                        unique-bidders: u0,
                        average-increment: u0,
                        duration-blocks: u0,
                        final-outcome: "ongoing",
                    }
                        (get-auction-stats property-id)
                    )))
                    (map-set auction-stats { property-id: property-id }
                        (merge current-stats { final-outcome: "sold" })
                    )
                )

                (ok {
                    winner: (some winner),
                    final-price: (get highest-bid auction),
                })
            )
            (begin
                (let ((current-stats (default-to {
                        total-bids: u0,
                        unique-bidders: u0,
                        average-increment: u0,
                        duration-blocks: u0,
                        final-outcome: "ongoing",
                    }
                        (get-auction-stats property-id)
                    )))
                    (map-set auction-stats { property-id: property-id }
                        (merge current-stats { final-outcome: "unsold" })
                    )
                )

                (ok {
                    winner: none,
                    final-price: u0,
                })
            )
        )
    )
)

(define-public (withdraw-bid (property-id uint))
    (let (
            (auction (unwrap! (get-auction property-id) err-property-not-found))
            (bid (unwrap! (get-bid property-id tx-sender) err-no-bids))
        )
        (asserts! (not (get is-active auction)) err-auction-still-active)
        (asserts! (not (is-eq (some tx-sender) (get highest-bidder auction)))
            err-not-highest-bidder
        )

        (map-delete bids {
            property-id: property-id,
            bidder: tx-sender,
        })

        (map-set user-balances { user: tx-sender } { balance: (+ (get-user-balance tx-sender) (get amount bid)) })

        (ok (get amount bid))
    )
)

(define-public (deposit-funds (amount uint))
    (begin
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

        (map-set user-balances { user: tx-sender } { balance: (+ (get-user-balance tx-sender) amount) })

        (ok amount)
    )
)

(define-public (withdraw-funds (amount uint))
    (let ((current-balance (get-user-balance tx-sender)))
        (asserts! (>= current-balance amount) err-insufficient-funds)

        (map-set user-balances { user: tx-sender } { balance: (- current-balance amount) })

        (try! (as-contract (stx-transfer? amount tx-sender tx-sender)))

        (ok amount)
    )
)

(define-public (cancel-auction (property-id uint))
    (let ((auction (unwrap! (get-auction property-id) err-property-not-found)))
        (asserts! (is-eq tx-sender (get seller auction)) err-owner-only)
        (asserts! (get is-active auction) err-auction-not-active)
        (asserts! (is-none (get highest-bidder auction)) err-no-bids)

        (map-set auctions { property-id: property-id }
            (merge auction { is-active: false })
        )

        (let ((current-stats (default-to {
                total-bids: u0,
                unique-bidders: u0,
                average-increment: u0,
                duration-blocks: u0,
                final-outcome: "ongoing",
            }
                (get-auction-stats property-id)
            )))
            (map-set auction-stats { property-id: property-id }
                (merge current-stats { final-outcome: "cancelled" })
            )
        )

        (var-set total-active-auctions (- (var-get total-active-auctions) u1))

        (ok property-id)
    )
)

;; Property Valuation System Public Functions
(define-public (register-valuator
        (license-number (string-ascii 50))
        (certification-level uint)
        (specialization (string-ascii 100))
    )
    (begin
        (asserts! (> certification-level u0) err-invalid-valuator)
        (asserts! (<= certification-level u5) err-invalid-valuator)
        (asserts! (is-none (get-valuator-credentials tx-sender))
            err-valuation-exists
        )

        (map-set valuator-credentials { valuator: tx-sender } {
            license-number: license-number,
            certification-level: certification-level,
            total-valuations: u0,
            accuracy-rating: u100,
            specialization: specialization,
            active-status: true,
        })

        (var-set total-registered-valuators
            (+ (var-get total-registered-valuators) u1)
        )

        (ok tx-sender)
    )
)

(define-public (create-property-valuation
        (property-id uint)
        (market-value uint)
        (assessed-value uint)
        (confidence-score uint)
        (comparable-sales-count uint)
        (market-trend (string-ascii 20))
        (valuation-notes (string-ascii 200))
    )
    (let ((property (unwrap! (get-property property-id) err-property-not-found)))
        (asserts! (is-valuator-registered tx-sender) err-valuator-not-registered)
        (asserts! (> market-value u0) err-bid-too-low)
        (asserts! (> assessed-value u0) err-bid-too-low)
        (asserts! (and (>= confidence-score u1) (<= confidence-score u100))
            err-invalid-confidence
        )
        (asserts! (is-none (get-property-valuation property-id))
            err-valuation-exists
        )

        (map-set property-valuations { property-id: property-id } {
            market-value: market-value,
            assessed-value: assessed-value,
            valuation-date: stacks-block-height,
            valuator: tx-sender,
            confidence-score: confidence-score,
            comparable-sales-count: comparable-sales-count,
            market-trend: market-trend,
            valuation-notes: valuation-notes,
        })

        ;; Update valuator stats
        (let ((current-creds (unwrap! (get-valuator-credentials tx-sender)
                err-valuator-not-registered
            )))
            (map-set valuator-credentials { valuator: tx-sender }
                (merge current-creds { total-valuations: (+ (get total-valuations current-creds) u1) })
            )
        )

        (var-set total-valuations (+ (var-get total-valuations) u1))

        (ok property-id)
    )
)

(define-public (add-property-comparable
        (property-id uint)
        (comparable-id uint)
        (comparable-address (string-ascii 100))
        (sale-price uint)
        (sale-date uint)
        (property-size uint)
        (similarity-score uint)
    )
    (begin
        (asserts! (is-valuator-registered tx-sender) err-valuator-not-registered)
        (asserts! (is-some (get-property property-id)) err-property-not-found)
        (asserts! (> sale-price u0) err-bid-too-low)
        (asserts! (> property-size u0) err-invalid-comparable)
        (asserts! (and (>= similarity-score u1) (<= similarity-score u100))
            err-invalid-confidence
        )
        (asserts! (is-none (get-property-comparable property-id comparable-id))
            err-valuation-exists
        )

        (map-set property-comparables {
            property-id: property-id,
            comparable-id: comparable-id,
        } {
            comparable-address: comparable-address,
            sale-price: sale-price,
            sale-date: sale-date,
            property-size: property-size,
            similarity-score: similarity-score,
        })

        (ok comparable-id)
    )
)

(define-public (update-valuator-status (active bool))
    (let ((current-creds (unwrap! (get-valuator-credentials tx-sender) err-valuator-not-registered)))
        (map-set valuator-credentials { valuator: tx-sender }
            (merge current-creds { active-status: active })
        )

        (ok active)
    )
)

(define-public (set-buy-now-price
        (property-id uint)
        (price uint)
    )
    (let ((auction (unwrap! (get-auction property-id) err-property-not-found)))
        (asserts! (is-eq tx-sender (get seller auction)) err-owner-only)
        (asserts! (get is-active auction) err-auction-not-active)
        (asserts! (> price (get reserve-price auction)) err-bid-too-low)

        (map-set auctions { property-id: property-id }
            (merge auction { buy-now-price: (some price) })
        )

        (ok price)
    )
)

(define-public (buy-now (property-id uint))
    (let (
            (auction (unwrap! (get-auction property-id) err-property-not-found))
            (property (unwrap! (get-property property-id) err-property-not-found))
            (buy-price (unwrap! (get buy-now-price auction) err-buy-now-not-set))
            (current-balance (get-user-balance tx-sender))
            (current-stats (default-to {
                total-bids: u0,
                unique-bidders: u0,
                average-increment: u0,
                duration-blocks: u0,
                final-outcome: "ongoing",
            }
                (get-auction-stats property-id)
            ))
        )
        (asserts! (get is-active auction) err-auction-not-active)
        (asserts! (< stacks-block-height (get end-block auction))
            err-auction-ended
        )
        (asserts! (>= current-balance buy-price) err-insufficient-funds)

        (match (get highest-bidder auction)
            previous-highest (map-set user-balances { user: previous-highest } { balance: (+ (get-user-balance previous-highest) (get highest-bid auction)) })
            true
        )

        (map-set user-balances { user: tx-sender } { balance: (- current-balance buy-price) })

        (map-set user-balances { user: (get seller auction) } { balance: (+ (get-user-balance (get seller auction)) buy-price) })

        (map-set properties { property-id: property-id }
            (merge property {
                owner: tx-sender,
                is-active: false,
            })
        )

        (map-set auctions { property-id: property-id }
            (merge auction { is-active: false })
        )

        (map-set auction-stats { property-id: property-id }
            (merge current-stats { final-outcome: "sold" })
        )

        (var-set total-active-auctions (- (var-get total-active-auctions) u1))

        (ok buy-price)
    )
)
