;; ClarityDev - Smart Contract IDE Platform
;; This contract manages project creation, collaboration, and deployment tracking

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u401))
(define-constant ERR_PROJECT_NOT_FOUND (err u404))
(define-constant ERR_PROJECT_EXISTS (err u409))
(define-constant ERR_INVALID_INPUT (err u400))

;; Data Variables
(define-data-var project-counter uint u0)
(define-data-var platform-fee uint u1000000) ;; 1 STX in microSTX

;; Data Maps
(define-map projects
  { project-id: uint }
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    owner: principal,
    collaborators: (list 10 principal),
    created-at: uint,
    last-updated: uint,
    is-public: bool,
    deployment-count: uint,
    contract-hash: (optional (buff 32))
  }
)

(define-map user-projects
  { user: principal }
  { project-ids: (list 50 uint) }
)

(define-map project-deployments
  { project-id: uint, deployment-id: uint }
  {
    deployer: principal,
    contract-address: principal,
    deployed-at: uint,
    gas-used: uint,
    status: (string-ascii 20)
  }
)

;; Read-only functions
(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

(define-read-only (get-user-projects (user principal))
  (default-to { project-ids: (list) } (map-get? user-projects { user: user }))
)

(define-read-only (get-project-count)
  (var-get project-counter)
)

(define-read-only (get-platform-fee)
  (var-get platform-fee)
)

(define-read-only (is-project-owner (project-id uint) (user principal))
  (match (get-project project-id)
    project (is-eq (get owner project) user)
    false
  )
)

(define-read-only (is-collaborator (project-id uint) (user principal))
  (match (get-project project-id)
    project 
      (or 
        (is-eq (get owner project) user)
        (is-some (index-of (get collaborators project) user))
      )
    false
  )
)

;; Public functions
(define-public (create-project (name (string-ascii 50)) (description (string-ascii 200)) (is-public bool))
  (let 
    (
      (project-id (+ (var-get project-counter) u1))
      (current-time block-height)
    )
    (asserts! (> (len name) u0) ERR_INVALID_INPUT)
    
    ;; Create the project
    (map-set projects
      { project-id: project-id }
      {
        name: name,
        description: description,
        owner: tx-sender,
        collaborators: (list),
        created-at: current-time,
        last-updated: current-time,
        is-public: is-public,
        deployment-count: u0,
        contract-hash: none
      }
    )
    
    ;; Update user's project list
    (let
      (
        (current-projects (get project-ids (get-user-projects tx-sender)))
        (updated-projects (unwrap-panic (as-max-len? (append current-projects project-id) u50)))
      )
      (map-set user-projects
        { user: tx-sender }
        { project-ids: updated-projects }
      )
    )
    
    ;; Update counter
    (var-set project-counter project-id)
    
    (ok project-id)
  )
)

(define-public (add-collaborator (project-id uint) (collaborator principal))
  (let
    (
      (project (unwrap! (get-project project-id) ERR_PROJECT_NOT_FOUND))
      (current-collaborators (get collaborators project))
    )
    (asserts! (is-project-owner project-id tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-none (index-of current-collaborators collaborator)) ERR_INVALID_INPUT)
    
    (let
      (
        (updated-collaborators (unwrap-panic (as-max-len? (append current-collaborators collaborator) u10)))
      )
      (map-set projects
        { project-id: project-id }
        (merge project {
          collaborators: updated-collaborators,
          last-updated: block-height
        })
      )
      
      ;; Add project to collaborator's project list
      (let
        (
          (collab-projects (get project-ids (get-user-projects collaborator)))
          (updated-collab-projects (unwrap-panic (as-max-len? (append collab-projects project-id) u50)))
        )
        (map-set user-projects
          { user: collaborator }
          { project-ids: updated-collab-projects }
        )
      )
    )
    
    (ok true)
  )
)

(define-public (update-project-hash (project-id uint) (new-hash (buff 32)))
  (let
    (
      (project (unwrap! (get-project project-id) ERR_PROJECT_NOT_FOUND))
    )
    (asserts! (is-collaborator project-id tx-sender) ERR_UNAUTHORIZED)
    
    (map-set projects
      { project-id: project-id }
      (merge project {
        contract-hash: (some new-hash),
        last-updated: block-height
      })
    )
    
    (ok true)
  )
)

(define-public (record-deployment (project-id uint) (contract-address principal) (gas-used uint))
  (let
    (
      (project (unwrap! (get-project project-id) ERR_PROJECT_NOT_FOUND))
      (deployment-id (+ (get deployment-count project) u1))
    )
    (asserts! (is-collaborator project-id tx-sender) ERR_UNAUTHORIZED)
    
    ;; Record deployment
    (map-set project-deployments
      { project-id: project-id, deployment-id: deployment-id }
      {
        deployer: tx-sender,
        contract-address: contract-address,
        deployed-at: block-height,
        gas-used: gas-used,
        status: "success"
      }
    )
    
    ;; Update project deployment count
    (map-set projects
      { project-id: project-id }
      (merge project {
        deployment-count: deployment-id,
        last-updated: block-height
      })
    )
    
    (ok deployment-id)
  )
)

(define-public (pay-platform-fee)
  (let
    (
      (fee (var-get platform-fee))
    )
    (try! (stx-transfer? fee tx-sender CONTRACT_OWNER))
    (ok true)
  )
)

;; Admin functions
(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set platform-fee new-fee)
    (ok true)
  )
)

;; Private functions
(define-private (is-valid-project-name (name (string-ascii 50)))
  (and (> (len name) u0) (<= (len name) u50))
)