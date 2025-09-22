;; Gov Chain - Citizen Engagement Scoring with Policy Impact Tracking
;; A decentralized governance platform for citizen participation and policy tracking

;; Contract constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_INVALID_POLICY (err u101))
(define-constant ERR_POLICY_NOT_FOUND (err u102))
(define-constant ERR_ALREADY_VOTED (err u103))
(define-constant ERR_VOTING_CLOSED (err u104))
(define-constant ERR_INVALID_SCORE (err u105))

;; Data variables
(define-data-var next-policy-id uint u1)
(define-data-var platform-active bool true)

;; Citizen engagement data
(define-map citizen-scores
  principal
  {
    total-score: uint,
    policies-engaged: uint,
    last-activity: uint
  }
)

;; Policy tracking data
(define-map policies
  uint
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    creator: principal,
    votes-for: uint,
    votes-against: uint,
    total-engagement: uint,
    status: (string-ascii 20),
    created-at: uint,
    voting-end: uint
  }
)

;; Track citizen votes on policies
(define-map citizen-votes
  { citizen: principal, policy-id: uint }
  { 
    vote: bool,
    timestamp: uint,
    engagement-points: uint
  }
)

;; Policy comments for engagement tracking
(define-map policy-comments
  { policy-id: uint, comment-id: uint }
  {
    author: principal,
    content: (string-ascii 280),
    timestamp: uint,
    likes: uint
  }
)

(define-map policy-comment-count uint uint)

;; Admin functions
(define-public (set-platform-status (active bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (var-set platform-active active)
    (ok true)
  )
)

;; Policy creation function
(define-public (create-policy 
  (title (string-ascii 100)) 
  (description (string-ascii 500))
  (voting-duration uint)
)
  (let
    (
      (policy-id (var-get next-policy-id))
      (current-time stacks-block-height)
    )
    (asserts! (var-get platform-active) ERR_NOT_AUTHORIZED)
    (asserts! (> (len title) u0) ERR_INVALID_POLICY)
    (asserts! (> (len description) u0) ERR_INVALID_POLICY)
    (asserts! (> voting-duration u0) ERR_INVALID_POLICY)
    
    (map-set policies policy-id
      {
        title: title,
        description: description,
        creator: tx-sender,
        votes-for: u0,
        votes-against: u0,
        total-engagement: u0,
        status: "active",
        created-at: current-time,
        voting-end: (+ current-time voting-duration)
      }
    )
    
    ;; Update creator's engagement score
    (update-citizen-score tx-sender u50)
    
    ;; Increment policy ID counter
    (var-set next-policy-id (+ policy-id u1))
    
    (ok policy-id)
  )
)

;; Voting function
(define-public (vote-on-policy (policy-id uint) (vote-for bool))
  (let
    (
      (policy (unwrap! (map-get? policies policy-id) ERR_POLICY_NOT_FOUND))
      (current-time stacks-block-height)
      (vote-key { citizen: tx-sender, policy-id: policy-id })
    )
    (asserts! (var-get platform-active) ERR_NOT_AUTHORIZED)
    (asserts! (< current-time (get voting-end policy)) ERR_VOTING_CLOSED)
    (asserts! (is-none (map-get? citizen-votes vote-key)) ERR_ALREADY_VOTED)
    
    ;; Record the vote
    (map-set citizen-votes vote-key
      {
        vote: vote-for,
        timestamp: stacks-block-height,
        engagement-points: u20
      }
    )
    
    ;; Update policy vote counts
    (if vote-for
      (map-set policies policy-id 
        (merge policy { 
          votes-for: (+ (get votes-for policy) u1),
          total-engagement: (+ (get total-engagement policy) u1)
        })
      )
      (map-set policies policy-id 
        (merge policy { 
          votes-against: (+ (get votes-against policy) u1),
          total-engagement: (+ (get total-engagement policy) u1)
        })
      )
    )
    
    ;; Update citizen engagement score
    (update-citizen-score tx-sender u20)
    
    (ok true)
  )
)

;; Comment on policy function
(define-public (comment-on-policy 
  (policy-id uint) 
  (content (string-ascii 280))
)
  (let
    (
      (policy (unwrap! (map-get? policies policy-id) ERR_POLICY_NOT_FOUND))
      (comment-count (default-to u0 (map-get? policy-comment-count policy-id)))
      (comment-id (+ comment-count u1))
    )
    (asserts! (var-get platform-active) ERR_NOT_AUTHORIZED)
    (asserts! (> (len content) u0) ERR_INVALID_POLICY)
    (asserts! (is-eq (get status policy) "active") ERR_VOTING_CLOSED)
    
    ;; Add comment
    (map-set policy-comments 
      { policy-id: policy-id, comment-id: comment-id }
      {
        author: tx-sender,
        content: content,
        timestamp: stacks-block-height,
        likes: u0
      }
    )
    
    ;; Update comment count
    (map-set policy-comment-count policy-id comment-id)
    
    ;; Update policy engagement
    (map-set policies policy-id
      (merge policy { 
        total-engagement: (+ (get total-engagement policy) u1)
      })
    )
    
    ;; Update citizen engagement score
    (update-citizen-score tx-sender u10)
    
    (ok comment-id)
  )
)

;; Close policy voting (admin or creator only)
(define-public (close-policy-voting (policy-id uint))
  (let
    (
      (policy (unwrap! (map-get? policies policy-id) ERR_POLICY_NOT_FOUND))
      (is-creator (is-eq tx-sender (get creator policy)))
      (is-admin (is-eq tx-sender CONTRACT_OWNER))
    )
    (asserts! (or is-creator is-admin) ERR_NOT_AUTHORIZED)
    (asserts! (is-eq (get status policy) "active") ERR_VOTING_CLOSED)
    
    ;; Determine outcome
    (let
      (
        (votes-for (get votes-for policy))
        (votes-against (get votes-against policy))
        (new-status (if (> votes-for votes-against) "passed" "rejected"))
      )
      (map-set policies policy-id
        (merge policy { status: new-status })
      )
      
      ;; Bonus points for policy creator if passed
      (if (is-eq new-status "passed")
        (update-citizen-score (get creator policy) u100)
        true
      )
      
      (ok new-status)
    )
  )
)

;; Internal function to update citizen engagement scores
(define-private (update-citizen-score (citizen principal) (points uint))
  (let
    (
      (current-score (default-to 
        { total-score: u0, policies-engaged: u0, last-activity: u0 }
        (map-get? citizen-scores citizen)
      ))
    )
    (map-set citizen-scores citizen
      {
        total-score: (+ (get total-score current-score) points),
        policies-engaged: (+ (get policies-engaged current-score) u1),
        last-activity: stacks-block-height
      }
    )
  )
)

;; Read-only functions for data retrieval

;; Get policy details
(define-read-only (get-policy (policy-id uint))
  (map-get? policies policy-id)
)

;; Get citizen score
(define-read-only (get-citizen-score (citizen principal))
  (default-to 
    { total-score: u0, policies-engaged: u0, last-activity: u0 }
    (map-get? citizen-scores citizen)
  )
)

;; Get citizen vote on specific policy
(define-read-only (get-citizen-vote (citizen principal) (policy-id uint))
  (map-get? citizen-votes { citizen: citizen, policy-id: policy-id })
)

;; Get policy comment
(define-read-only (get-policy-comment (policy-id uint) (comment-id uint))
  (map-get? policy-comments { policy-id: policy-id, comment-id: comment-id })
)

;; Get total comment count for policy
(define-read-only (get-policy-comment-count (policy-id uint))
  (default-to u0 (map-get? policy-comment-count policy-id))
)

;; Get current policy ID counter
(define-read-only (get-next-policy-id)
  (var-get next-policy-id)
)

;; Check if platform is active
(define-read-only (is-platform-active)
  (var-get platform-active)
)

;; Get policy engagement metrics
(define-read-only (get-policy-metrics (policy-id uint))
  (match (map-get? policies policy-id)
    policy (ok {
      total-votes: (+ (get votes-for policy) (get votes-against policy)),
      approval-rate: (if (> (+ (get votes-for policy) (get votes-against policy)) u0)
        (/ (* (get votes-for policy) u100) (+ (get votes-for policy) (get votes-against policy)))
        u0
      ),
      engagement-score: (get total-engagement policy),
      status: (get status policy)
    })
    ERR_POLICY_NOT_FOUND
  )
)

;; Calculate citizen engagement level based on score
(define-read-only (get-citizen-level (citizen principal))
  (let
    (
      (score-data (get-citizen-score citizen))
      (total-score (get total-score score-data))
    )
    (if (>= total-score u1000)
      "Expert"
      (if (>= total-score u500)
        "Advanced"
        (if (>= total-score u200)
          "Intermediate"
          (if (>= total-score u50)
            "Beginner"
            "Newcomer"
          )
        )
      )
    )
  )
)