# =============================================================================
# AIcord — GitHub Repository Initialization Script
# Creates repo, milestones (sprints), labels (epics), and all issues from backlog
# =============================================================================

param(
    [string]$RepoName = "AIcord",
    [string]$RepoDescription = "AI-native community platform with real-time messaging, thread summarization, semantic search, and intelligent moderation",
    [switch]$Private,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

# --- Preflight checks --------------------------------------------------------
Write-Host "`n=== AIcord GitHub Initialization ===" -ForegroundColor Cyan

# Check gh CLI
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    Write-Error "GitHub CLI (gh) is not installed. Install from https://cli.github.com/"
    exit 1
}

# Check auth
$authStatus = gh auth status 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Error "Not authenticated with GitHub CLI. Run 'gh auth login' first."
    exit 1
}

$ghUser = gh api user --jq '.login' 2>$null
Write-Host "Authenticated as: $ghUser" -ForegroundColor Green

# --- Create Repository --------------------------------------------------------
Write-Host "`n--- Creating repository ---" -ForegroundColor Yellow

$visibility = if ($Private) { "--private" } else { "--public" }

$existingRepo = gh repo view "$ghUser/$RepoName" --json name 2>$null
if ($existingRepo) {
    Write-Host "Repository $ghUser/$RepoName already exists, using it." -ForegroundColor Yellow
} else {
    if ($DryRun) {
        Write-Host "[DRY RUN] Would create repo: $ghUser/$RepoName" -ForegroundColor Magenta
    } else {
        gh repo create $RepoName --description $RepoDescription $visibility --clone=false
        Write-Host "Created repository: $ghUser/$RepoName" -ForegroundColor Green
    }
}

$repo = "$ghUser/$RepoName"

# --- Initialize git locally and push -----------------------------------------
Write-Host "`n--- Initializing local git repository ---" -ForegroundColor Yellow

$projectRoot = Split-Path -Parent $PSScriptRoot

Push-Location $projectRoot

if (-not (Test-Path ".git")) {
    git init
    git branch -M main
}

# Create .gitignore if it doesn't exist
if (-not (Test-Path ".gitignore")) {
    @"
node_modules/
.env
.env.*
!.env.example
dist/
build/
*.log
.DS_Store
Thumbs.db
"@ | Set-Content ".gitignore"
}

# Create initial README if it doesn't exist
if (-not (Test-Path "README.md")) {
    @"
# AIcord

AI-native community platform with real-time messaging, thread summarization, semantic search, and intelligent moderation.

## Documentation

- [Vision Document](docs/vision.md)
- [Engineering Specification](docs/engineering-spec.md)
- [Product Backlog](docs/backlog.md)
"@ | Set-Content "README.md"
}

git add -A
git commit -m "Initial commit: project documentation and backlog" --allow-empty 2>$null

if (-not $DryRun) {
    $remoteExists = git remote get-url origin 2>$null
    if ($remoteExists) {
        git remote set-url origin "https://github.com/$repo.git"
    } else {
        git remote add origin "https://github.com/$repo.git"
    }
    git push -u origin main 2>$null
}

Pop-Location

# --- Create Milestones (Sprints) ----------------------------------------------
Write-Host "`n--- Creating milestones (sprints) ---" -ForegroundColor Yellow

$milestones = @(
    @{ title = "S1: Infrastructure Bootstrap (Weeks 1-2)"; description = "All infrastructure provisioned. Dev environments working. Auth registration/login functional. Service template and logging standards established." }
    @{ title = "S2: Core Messaging Begins (Weeks 3-4)"; description = "Users can register, login (email + OAuth), create/join servers, and send messages via WebSocket. Web client shell with basic messaging." }
    @{ title = "S3: Core Messaging + Threads + Permissions (Weeks 5-6)"; description = "Full channel/thread CRUD. Edit/delete/reply messages. Role and permission system functional. Thread view in web client." }
    @{ title = "S4: M1 Complete - Core Messaging (Weeks 7-8)"; description = "Milestone 1 complete. Full messaging: send/edit/delete/reply/react, file uploads, presence, unread tracking, permissions enforced. Web client fully functional." }
    @{ title = "S5: AI Foundation Begins (Weeks 9-10)"; description = "AI Pipeline operational. Embeddings generated for all messages. Inference cache and model routing working. Desktop client shipping. Mobile messaging MVP started." }
    @{ title = "S6: M2 Complete - AI Foundation (Weeks 11-12)"; description = "Milestone 2 complete. AI Pipeline fully operational with tiered latency, cost controls, graceful degradation. Monitoring/alerting/tracing/rate-limiting operational." }
    @{ title = "S7: Summarization + Search Begins (Weeks 13-14)"; description = "Thread summarization working (auto + on-demand). Search indices populated. Query understanding parsing natural-language queries. Web client renders summaries." }
    @{ title = "S8: M3 Complete - Summarization + Search (Weeks 15-16)"; description = "Milestone 3 complete. Full summarization and search with hybrid retrieval, answer synthesis, authority ranking, and permissions." }
    @{ title = "S9: Moderation Begins (Weeks 17-18)"; description = "Moderation pipeline operational. Tier 1 auto-resolve and Tier 2 flag-and-hold working end-to-end. Appeal flow implemented. Dashboard UI started." }
    @{ title = "S10: M4 Complete - Moderation (Weeks 19-20)"; description = "Milestone 4 complete. Full moderation: Tier 1 + 2, dashboard with actions, norm calibration, appeal flow, audit logs. Security hardening and GDPR compliance." }
    @{ title = "S11: Digest + Polish Begins (Weeks 21-22)"; description = "Notification classification and relevance scoring working. Daily digest generation operational. Digest UI on web. Push notifications for Tier 1 events." }
    @{ title = "S12: M5 Complete - Digest + Polish (Weeks 23-24)"; description = "Milestone 5 complete. All Phase 1 features polished. Edge cases handled. Performance optimized. UX refined across all clients." }
    @{ title = "S13: M6 Launch (Weeks 25-26)"; description = "Launch. All readiness criteria verified. Load and chaos tests passed. Incident response operational. Public beta begins." }
)

$milestoneMap = @{}

foreach ($ms in $milestones) {
    if ($DryRun) {
        Write-Host "[DRY RUN] Would create milestone: $($ms.title)" -ForegroundColor Magenta
        $milestoneMap[$ms.title] = 0
    } else {
        $existing = gh api "repos/$repo/milestones" --paginate --jq ".[] | select(.title == `"$($ms.title)`") | .number" 2>$null
        if ($existing) {
            Write-Host "  Milestone exists: $($ms.title)" -ForegroundColor DarkGray
            $milestoneMap[$ms.title] = [int]$existing
        } else {
            $result = gh api "repos/$repo/milestones" -X POST -f title="$($ms.title)" -f description="$($ms.description)" -f state="open" --jq '.number'
            $milestoneMap[$ms.title] = [int]$result
            Write-Host "  Created milestone: $($ms.title)" -ForegroundColor Green
        }
    }
}

# --- Create Labels (Epics + Metadata) ----------------------------------------
Write-Host "`n--- Creating labels ---" -ForegroundColor Yellow

$labels = @(
    @{ name = "epic:1-infrastructure";   color = "0e8a16"; description = "Epic 1: Infrastructure & DevOps Foundation" }
    @{ name = "epic:2-identity";         color = "1d76db"; description = "Epic 2: Identity & Authentication" }
    @{ name = "epic:3-server-channel";   color = "5319e7"; description = "Epic 3: Server & Channel Management" }
    @{ name = "epic:4-messaging";        color = "d93f0b"; description = "Epic 4: Real-Time Messaging Engine" }
    @{ name = "epic:5-permissions";      color = "fbca04"; description = "Epic 5: Permissions & Role System" }
    @{ name = "epic:6-ai-pipeline";      color = "006b75"; description = "Epic 6: AI Inference Pipeline" }
    @{ name = "epic:7-summarization";    color = "b60205"; description = "Epic 7: Thread Summarization" }
    @{ name = "epic:8-search";           color = "c5def5"; description = "Epic 8: Semantic Search" }
    @{ name = "epic:9-moderation";       color = "d4c5f9"; description = "Epic 9: AI Moderation (Tier 1 + 2)" }
    @{ name = "epic:10-notifications";   color = "bfdadc"; description = "Epic 10: Notification & Digest Engine" }
    @{ name = "epic:11-web-client";      color = "f9d0c4"; description = "Epic 11: Web Client" }
    @{ name = "epic:12-desktop-mobile";  color = "c2e0c6"; description = "Epic 12: Desktop & Mobile Clients" }
    @{ name = "epic:13-observability";   color = "fef2c0"; description = "Epic 13: Observability, Security & Launch Readiness" }
    @{ name = "backend";                 color = "0075ca"; description = "Backend work" }
    @{ name = "frontend";               color = "e4e669"; description = "Frontend work" }
    @{ name = "ai/ml";                   color = "7057ff"; description = "AI/ML work" }
    @{ name = "polish";                  color = "ededed"; description = "Polish / bug fix / tuning" }
    @{ name = "launch";                  color = "b60205"; description = "Launch readiness" }
)

foreach ($label in $labels) {
    if ($DryRun) {
        Write-Host "[DRY RUN] Would create label: $($label.name)" -ForegroundColor Magenta
    } else {
        $existing = gh label list --repo $repo --search $label.name --json name --jq ".[].name" 2>$null
        if ($existing -contains $label.name) {
            Write-Host "  Label exists: $($label.name)" -ForegroundColor DarkGray
        } else {
            gh label create $label.name --repo $repo --color $label.color --description $label.description 2>$null
            Write-Host "  Created label: $($label.name)" -ForegroundColor Green
        }
    }
}

# --- Helper: create issue -----------------------------------------------------
function New-GHIssue {
    param(
        [string]$Title,
        [string]$Body,
        [string[]]$Labels,
        [string]$Milestone
    )

    $labelStr = ($Labels | ForEach-Object { "--label `"$_`"" }) -join " "
    $msNumber = $milestoneMap[$Milestone]

    if ($DryRun) {
        Write-Host "[DRY RUN] Would create issue: $Title (milestone=$Milestone, labels=$($Labels -join ','))" -ForegroundColor Magenta
        return
    }

    $args = @("issue", "create", "--repo", $repo, "--title", $Title, "--body", $Body)
    foreach ($l in $Labels) {
        $args += "--label"
        $args += $l
    }
    if ($msNumber) {
        $args += "--milestone"
        $args += $msNumber.ToString()
    }

    $result = & gh @args 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  Created: $Title" -ForegroundColor Green
    } else {
        Write-Host "  FAILED: $Title — $result" -ForegroundColor Red
    }

    # Rate limit: small delay to avoid hitting GitHub API limits
    Start-Sleep -Milliseconds 500
}

# --- Create Issues ------------------------------------------------------------
Write-Host "`n--- Creating issues ---" -ForegroundColor Yellow

# =============================================================================
# SPRINT 1
# =============================================================================

New-GHIssue -Title "US-1.1: Container Orchestration Setup" -Labels @("epic:1-infrastructure", "backend") -Milestone "S1: Infrastructure Bootstrap (Weeks 1-2)" -Body @"
**Story:** As a developer, I want a container orchestration cluster provisioned in at least two regions, so that all services can be deployed, scaled, and managed from day one.

**Story Points:** 8
**Assigned To:** Backend-Msg 1

## Acceptance Tests
- [ ] T1: Deploy a hello-world container to both regions — Container runs and responds to health checks in < 60s per region
- [ ] T2: Scale container from 1 to 3 replicas — All 3 replicas become healthy within 2 minutes
- [ ] T3: Kill a replica — Orchestrator replaces it automatically within 30s
- [ ] T4: Run ``kubectl get nodes`` (or equivalent) — Shows nodes in 2 distinct availability zones
"@

New-GHIssue -Title "US-1.2: CI/CD Pipeline" -Labels @("epic:1-infrastructure", "backend") -Milestone "S1: Infrastructure Bootstrap (Weeks 1-2)" -Body @"
**Story:** As a developer, I want an automated CI/CD pipeline that builds, tests, and deploys every merged PR, so that code reaches staging within minutes and production within one manual approval.

**Story Points:** 8
**Assigned To:** Backend-Msg 2

## Acceptance Tests
- [ ] T1: Push a commit to ``main`` — CI triggers within 30s, runs lint + unit tests + build
- [ ] T2: CI passes — Artifact is pushed to container registry and deployed to staging automatically
- [ ] T3: CI fails (introduce a failing test) — Deploy is blocked; PR author is notified
- [ ] T4: Approve production deploy — Artifact rolls out to production with zero-downtime (rolling update)
- [ ] T5: Rollback production — Previous version is restored within 2 minutes
"@

New-GHIssue -Title "US-1.3: Data Store Provisioning" -Labels @("epic:1-infrastructure", "backend") -Milestone "S1: Infrastructure Bootstrap (Weeks 1-2)" -Body @"
**Story:** As a developer, I want the primary relational DB, document store, vector store, cache layer, and object storage provisioned and accessible from all services, so that data persistence is available before service development begins.

**Story Points:** 8
**Assigned To:** Backend-AI 1

## Acceptance Tests
- [ ] T1: Write and read a row to the relational DB from a test service — Round-trip < 10ms
- [ ] T2: Write and read a document to the document store — Round-trip < 15ms
- [ ] T3: Insert and query a vector in the vector store — ANN query returns the inserted vector as top result
- [ ] T4: Set and get a key in the cache layer — Round-trip < 5ms
- [ ] T5: Upload and download a 1MB file to object storage — Round-trip < 2s
- [ ] T6: Verify encryption at rest is enabled for all stores
"@

New-GHIssue -Title "US-1.4: Event Bus Setup" -Labels @("epic:1-infrastructure", "backend") -Milestone "S1: Infrastructure Bootstrap (Weeks 1-2)" -Body @"
**Story:** As a developer, I want a message broker deployed and configured for pub/sub event delivery, so that services can communicate asynchronously from Sprint 2 onward.

**Story Points:** 5
**Assigned To:** Backend-AI 2

## Acceptance Tests
- [ ] T1: Publish a test event to a topic — Event received by subscribed consumer within 100ms
- [ ] T2: Publish 10,000 events/second — Consumer processes all events with < 1% loss
- [ ] T3: Consumer goes offline, comes back — Missed events are replayed from offset
- [ ] T4: Create and destroy topics programmatically
"@

New-GHIssue -Title "US-1.5: Development Environment Parity" -Labels @("epic:1-infrastructure", "backend") -Milestone "S1: Infrastructure Bootstrap (Weeks 1-2)" -Body @"
**Story:** As a developer, I want a local development environment that mirrors staging (containerized services, same DB schemas, same event bus), so that I can develop and test locally with confidence.

**Story Points:** 5
**Assigned To:** Frontend-Web

## Acceptance Tests
- [ ] T1: Run ``make dev-up`` (or equivalent) — All services start locally within 3 minutes
- [ ] T2: Send a test message through the local Gateway — Message is persisted and an event is published
- [ ] T3: Local environment uses same DB migrations as staging — Schema diff returns zero differences
"@

New-GHIssue -Title "US-1.6: Service Template & Boilerplate" -Labels @("epic:1-infrastructure", "backend") -Milestone "S1: Infrastructure Bootstrap (Weeks 1-2)" -Body @"
**Story:** As a developer, I want a standardized service template with health checks, structured logging, configuration management, and event bus integration, so that new services can be scaffolded in < 30 minutes.

**Story Points:** 3
**Assigned To:** Frontend-Mobile

## Acceptance Tests
- [ ] T1: Scaffold a new service from the template — Service compiles, starts, and responds to ``/health``
- [ ] T2: Service emits a structured JSON log on startup
- [ ] T3: Service reads config from environment variables
- [ ] T4: Service publishes an event on the event bus
"@

New-GHIssue -Title "US-2.1: Email + Password Registration" -Labels @("epic:2-identity", "backend") -Milestone "S1: Infrastructure Bootstrap (Weeks 1-2)" -Body @"
**Story:** As a new user, I want to register with my email and a password, so that I can create an account and access the platform.

**Story Points:** 5
**Assigned To:** Backend-Msg 1
**Dependencies:** US-1.3

## Acceptance Tests
- [ ] T1: Register with valid email and password (8+ chars, mixed case + number) — Account created, verification email sent, 201 response
- [ ] T2: Register with already-used email — 409 Conflict with clear error message
- [ ] T3: Register with weak password ("1234") — 400 Bad Request with password requirements
- [ ] T4: Verify email with link from verification email — Account status changes to ``verified``
- [ ] T5: Attempt login before verification — 403 with "please verify your email" message
- [ ] T6: Verify password is stored as bcrypt hash (cost 12+) — Raw password is not present in any DB column
"@

New-GHIssue -Title "US-2.2: Email + Password Login" -Labels @("epic:2-identity", "backend") -Milestone "S1: Infrastructure Bootstrap (Weeks 1-2)" -Body @"
**Story:** As a registered user, I want to log in with my email and password, so that I receive an access token and can use the platform.

**Story Points:** 3
**Assigned To:** Backend-Msg 1
**Dependencies:** US-2.1

## Acceptance Tests
- [ ] T1: Login with correct credentials — 200 response with JWT access token (15-min TTL) and refresh token (30-day TTL)
- [ ] T2: Login with wrong password — 401 Unauthorized, no token issued
- [ ] T3: Login with non-existent email — 401 Unauthorized (same response — no user enumeration)
- [ ] T4: Decode JWT — Contains ``user_id``, ``exp``, ``iat``, no sensitive data
"@

New-GHIssue -Title "US-13.1: Structured Logging Across Services" -Labels @("epic:13-observability", "backend") -Milestone "S1: Infrastructure Bootstrap (Weeks 1-2)" -Body @"
**Story:** As an operator, I want all services to emit structured JSON logs with correlation IDs, so that I can trace requests across the entire system.

**Story Points:** 5
**Assigned To:** Backend-AI 1
**Dependencies:** US-1.6

## Acceptance Tests
- [ ] T1: Send a message end-to-end — All services log entries with the same correlation ID
- [ ] T2: Log entries include service name, timestamp, level, message — All fields present in JSON
- [ ] T3: PII is scrubbed from logs — No email, password, or message content in logs
- [ ] T4: Logs searchable in centralized logging system — Query by correlation ID returns full trace
"@

# =============================================================================
# SPRINT 2
# =============================================================================

New-GHIssue -Title "US-2.3: Token Refresh & Session Management" -Labels @("epic:2-identity", "backend") -Milestone "S2: Core Messaging Begins (Weeks 3-4)" -Body @"
**Story:** As a logged-in user, I want my session to persist seamlessly via token refresh, so that I don't have to log in every 15 minutes.

**Story Points:** 5
**Assigned To:** Backend-Msg 1
**Dependencies:** US-2.2

## Acceptance Tests
- [ ] T1: Call ``/auth/refresh`` with valid refresh token — New access token issued, refresh token rotated
- [ ] T2: Reuse an already-rotated refresh token — All sessions for that user are invalidated (token theft detection)
- [ ] T3: Refresh token after 30 days — 401 — refresh token expired, user must re-login
- [ ] T4: Logout — Refresh token is revoked, subsequent refresh fails
"@

New-GHIssue -Title "US-2.4: OAuth Login (Google, GitHub)" -Labels @("epic:2-identity", "backend") -Milestone "S2: Core Messaging Begins (Weeks 3-4)" -Body @"
**Story:** As a user, I want to register/login via Google or GitHub, so that I can use the platform without creating a separate password.

**Story Points:** 5
**Assigned To:** Backend-Msg 1
**Dependencies:** US-2.2

## Acceptance Tests
- [ ] T1: Click "Login with Google" -> complete OAuth flow — Account created (if new) or logged in (if existing), tokens issued
- [ ] T2: Click "Login with GitHub" -> complete OAuth flow — Same as T1
- [ ] T3: OAuth with email that matches existing password account — Accounts are linked; user can log in with either method
- [ ] T4: OAuth provider returns error — User sees a clear error message, not a stack trace
"@

New-GHIssue -Title "US-2.6: Gateway Authentication Middleware" -Labels @("epic:2-identity", "backend") -Milestone "S2: Core Messaging Begins (Weeks 3-4)" -Body @"
**Story:** As the API Gateway, I want to validate JWT tokens on every request and reject unauthenticated calls, so that no unauthenticated request reaches any backend service.

**Story Points:** 5
**Assigned To:** Backend-Msg 2
**Dependencies:** US-2.2

## Acceptance Tests
- [ ] T1: Request with valid Bearer token — Request forwarded to backend service with ``X-User-Id`` header
- [ ] T2: Request with expired token — 401 Unauthorized
- [ ] T3: Request with malformed token — 401 Unauthorized
- [ ] T4: Request with no Authorization header — 401 Unauthorized
- [ ] T5: Request to public endpoints (``/auth/register``, ``/auth/login``) — Passes without token
"@

New-GHIssue -Title "US-2.7: User Profile CRUD" -Labels @("epic:2-identity", "backend") -Milestone "S2: Core Messaging Begins (Weeks 3-4)" -Body @"
**Story:** As a user, I want to view and edit my display name, avatar, and status, so that other users can identify me across servers.

**Story Points:** 3
**Assigned To:** Backend-Msg 2
**Dependencies:** US-2.1

## Acceptance Tests
- [ ] T1: GET ``/users/@me`` — Returns current user profile
- [ ] T2: PATCH ``/users/@me`` with new display name — Display name updated, 200 response
- [ ] T3: Upload avatar image (< 5MB, PNG/JPG) — Avatar URL updated, image served via CDN
- [ ] T4: Upload avatar > 5MB — 413 Payload Too Large
- [ ] T5: Set custom status text (max 128 chars) — Status visible to other users in shared servers
"@

New-GHIssue -Title "US-3.1: Create Server" -Labels @("epic:3-server-channel", "backend") -Milestone "S2: Core Messaging Begins (Weeks 3-4)" -Body @"
**Story:** As a user, I want to create a new server with a name and optional icon, so that I can start a community.

**Story Points:** 3
**Assigned To:** Backend-AI 1
**Dependencies:** US-1.3

## Acceptance Tests
- [ ] T1: POST ``/servers`` with name "My Community" — Server created, creator is owner, default #general channel auto-created
- [ ] T2: Server name < 2 characters — 400 Bad Request
- [ ] T3: Server name > 100 characters — 400 Bad Request
- [ ] T4: Server has default ``ai_config`` with all AI features enabled
"@

New-GHIssue -Title "US-3.2: Join & Leave Server" -Labels @("epic:3-server-channel", "backend") -Milestone "S2: Core Messaging Begins (Weeks 3-4)" -Body @"
**Story:** As a user, I want to join a server via invite link and leave servers I've joined, so that I can participate in communities.

**Story Points:** 3
**Assigned To:** Backend-AI 1
**Dependencies:** US-3.1

## Acceptance Tests
- [ ] T1: Generate invite link for a server — Returns a unique invite code/URL
- [ ] T2: Use invite link to join — User added as member, ``member.joined`` event published
- [ ] T3: Use expired invite link — 410 Gone
- [ ] T4: Leave server — User removed from members, ``member.left`` event published
- [ ] T5: Owner tries to leave without transferring ownership — 400
"@

New-GHIssue -Title "US-4.1: WebSocket Connection Lifecycle" -Labels @("epic:4-messaging", "backend") -Milestone "S2: Core Messaging Begins (Weeks 3-4)" -Body @"
**Story:** As a client, I want to establish, maintain, and recover a WebSocket connection to the Gateway, so that I receive real-time events.

**Story Points:** 8
**Assigned To:** Backend-AI 2
**Dependencies:** US-2.6

## Acceptance Tests
- [ ] T1: Open WSS connection with valid token — Receive ``READY`` event with user, servers, unread counts, session_id
- [ ] T2: Open WSS with invalid token — Connection rejected with 4001 close code
- [ ] T3: Send ``HEARTBEAT`` every 30s — Connection stays alive
- [ ] T4: Miss 2 heartbeats — Server closes connection, client triggers reconnect
- [ ] T5: Reconnect after drop — Client receives missed events from last ``seq`` number
- [ ] T6: Open connections from 2 clients (web + mobile) — Both receive events independently
"@

New-GHIssue -Title "US-4.2: Send Message" -Labels @("epic:4-messaging", "backend") -Milestone "S2: Core Messaging Begins (Weeks 3-4)" -Body @"
**Story:** As a user, I want to send a text message to a channel, so that other members can see it in real time.

**Story Points:** 5
**Assigned To:** Backend-AI 2
**Dependencies:** US-4.1

## Acceptance Tests
- [ ] T1: Send "Hello world" to #general — Message persisted, ``MESSAGE_CREATE`` event pushed
- [ ] T2: Message appears within 100ms (p95)
- [ ] T3: Message has snowflake-style ID (time-sortable)
- [ ] T4: Message > 4,000 characters — 400 Bad Request
- [ ] T5: User without ``SEND_MESSAGES`` permission — 403 Forbidden
- [ ] T6: Message includes @mention — ``mentions`` array contains the mentioned user's ID
"@

New-GHIssue -Title "US-11.1: Application Shell & Navigation" -Labels @("epic:11-web-client", "frontend") -Milestone "S2: Core Messaging Begins (Weeks 3-4)" -Body @"
**Story:** As a user, I want a sidebar with my servers, a channel list, and a main content area, so that I can navigate the platform efficiently.

**Story Points:** 8
**Assigned To:** Frontend-Web
**Dependencies:** US-2.6

## Acceptance Tests
- [ ] T1: Load app after login — Server list in left sidebar, channels for selected server, main content area
- [ ] T2: Click a server — Channel list updates, first channel opens
- [ ] T3: Click a channel — Messages load in main area, channel highlighted in sidebar
- [ ] T4: Unread indicators — Channels with unread messages have badge/bold styling
- [ ] T5: Responsive at 1024px and above
"@

New-GHIssue -Title "US-11.2: Message List & Composition" -Labels @("epic:11-web-client", "frontend") -Milestone "S2: Core Messaging Begins (Weeks 3-4)" -Body @"
**Story:** As a user, I want to view messages in a scrollable feed and compose new messages in an input area, so that I can participate in conversations.

**Story Points:** 8
**Assigned To:** Frontend-Mobile
**Dependencies:** US-4.2

## Acceptance Tests
- [ ] T1: Messages render with author, avatar, timestamp, and content
- [ ] T2: New message arrives via WebSocket — Appended in real time, auto-scrolls if at bottom
- [ ] T3: User scrolls up — Auto-scroll disabled, "New messages" indicator appears
- [ ] T4: Compose and send a message — Optimistic UI, confirmed by server
- [ ] T5: Reply to a message — Compose area shows reply preview
- [ ] T6: Edit own message — Inline edit mode
- [ ] T7: Delete own message — Message removed from feed
"@

# =============================================================================
# SPRINT 3
# =============================================================================

New-GHIssue -Title "US-3.3: Channel CRUD" -Labels @("epic:3-server-channel", "backend") -Milestone "S3: Core Messaging + Threads + Permissions (Weeks 5-6)" -Body @"
**Story:** As a server admin, I want to create, edit, reorder, and delete text channels, so that I can organize the server's communication structure.

**Story Points:** 5
**Assigned To:** Backend-Msg 1
**Dependencies:** US-3.1

## Acceptance Tests
- [ ] T1: Create text channel "backend-dev" — Visible to members with ``VIEW_CHANNEL``
- [ ] T2: Edit channel name and topic — ``CHANNEL_UPDATE`` event pushed
- [ ] T3: Reorder channels — New order reflected in GET response
- [ ] T4: Delete channel — Channel and messages soft-deleted
- [ ] T5: Non-admin creates channel — 403 Forbidden
"@

New-GHIssue -Title "US-3.4: Channel Categories" -Labels @("epic:3-server-channel", "backend") -Milestone "S3: Core Messaging + Threads + Permissions (Weeks 5-6)" -Body @"
**Story:** As a server admin, I want to group channels under named categories, so that the server sidebar is organized.

**Story Points:** 3
**Assigned To:** Backend-Msg 1
**Dependencies:** US-3.3

## Acceptance Tests
- [ ] T1: Create category "Development" — Category appears in server channel list
- [ ] T2: Move channel into category — Channel's ``category_id`` updated
- [ ] T3: Collapse category in client — Channels hidden (client-side state)
- [ ] T4: Delete category — Channels become uncategorized, not deleted
"@

New-GHIssue -Title "US-3.5: Thread Creation & Management" -Labels @("epic:3-server-channel", "backend") -Milestone "S3: Core Messaging + Threads + Permissions (Weeks 5-6)" -Body @"
**Story:** As a user, I want to start a thread from any message, so that I can have a focused conversation without cluttering the main channel.

**Story Points:** 5
**Assigned To:** Backend-Msg 2
**Dependencies:** US-4.2

## Acceptance Tests
- [ ] T1: Create thread from a message — ``thread.created`` event published
- [ ] T2: Post message in thread — Stored with ``thread_id``, visible only in thread view
- [ ] T3: Thread ``message_count`` updates accurately
- [ ] T4: Archive thread — ``is_archived: true``, no new messages allowed
- [ ] T5: Lock thread — ``is_locked: true``, only admins can post
- [ ] T6: ``last_activity`` timestamp updates on new message
"@

New-GHIssue -Title "US-4.3: Edit Message" -Labels @("epic:4-messaging", "backend") -Milestone "S3: Core Messaging + Threads + Permissions (Weeks 5-6)" -Body @"
**Story:** As a message author, I want to edit my own message, so that I can fix mistakes.

**Story Points:** 3
**Assigned To:** Backend-Msg 2
**Dependencies:** US-4.2

## Acceptance Tests
- [ ] T1: PATCH ``/messages/{id}`` — Content updated, ``is_edited: true``, ``MESSAGE_UPDATE`` event pushed
- [ ] T2: Non-author attempts edit — 403 Forbidden
- [ ] T3: Admin edits any message (with ``MANAGE_MESSAGES``) — Edit succeeds
"@

New-GHIssue -Title "US-4.4: Delete Message" -Labels @("epic:4-messaging", "backend") -Milestone "S3: Core Messaging + Threads + Permissions (Weeks 5-6)" -Body @"
**Story:** As a message author or moderator, I want to delete a message, so that inappropriate or incorrect content is removed.

**Story Points:** 3
**Assigned To:** Backend-Msg 2
**Dependencies:** US-4.2

## Acceptance Tests
- [ ] T1: Author deletes own message — ``is_deleted: true``, ``MESSAGE_DELETE`` event pushed
- [ ] T2: Admin deletes any message — Delete succeeds
- [ ] T3: Non-author without permissions — 403 Forbidden
- [ ] T4: ``message.deleted`` event published to Event Bus
"@

New-GHIssue -Title "US-4.5: Message Replies" -Labels @("epic:4-messaging", "backend") -Milestone "S3: Core Messaging + Threads + Permissions (Weeks 5-6)" -Body @"
**Story:** As a user, I want to reply to a specific message, so that the context of my response is clear.

**Story Points:** 3
**Assigned To:** Backend-Msg 1
**Dependencies:** US-4.2

## Acceptance Tests
- [ ] T1: Send message with ``reply_to`` set — Client renders as reply with preview of parent
- [ ] T2: Reply to message in different channel — 400 Bad Request
- [ ] T3: Parent message is deleted — Reply remains visible, parent preview shows "Original message deleted"
"@

New-GHIssue -Title "US-4.7: Typing Indicators" -Labels @("epic:4-messaging", "backend") -Milestone "S3: Core Messaging + Threads + Permissions (Weeks 5-6)" -Body @"
**Story:** As a user, I want to see when other users are typing in a channel, so that I know a response is coming.

**Story Points:** 2
**Assigned To:** Backend-AI 2
**Dependencies:** US-4.1

## Acceptance Tests
- [ ] T1: User A starts typing — User B receives ``TYPING_START`` event
- [ ] T2: User A stops typing (no event for 8s) — Typing indicator disappears
- [ ] T3: 5 users typing simultaneously — All 5 shown
"@

New-GHIssue -Title "US-5.1: Role CRUD" -Labels @("epic:5-permissions", "backend") -Milestone "S3: Core Messaging + Threads + Permissions (Weeks 5-6)" -Body @"
**Story:** As a server admin, I want to create, edit, and delete custom roles, so that I can define permission groups for my community.

**Story Points:** 5
**Assigned To:** Backend-AI 1
**Dependencies:** US-3.1

## Acceptance Tests
- [ ] T1: Create role "Moderator" with ``MANAGE_MESSAGES``, ``VIEW_MODERATION`` — Role created, assignable
- [ ] T2: Edit role (add ``BAN_MEMBERS``) — Permission updated
- [ ] T3: Delete role — Members revert to @everyone defaults
- [ ] T4: Roles have ``position`` for hierarchy
- [ ] T5: Non-admin creates role — 403 Forbidden
"@

New-GHIssue -Title "US-5.2: Assign/Remove Roles" -Labels @("epic:5-permissions", "backend") -Milestone "S3: Core Messaging + Threads + Permissions (Weeks 5-6)" -Body @"
**Story:** As a server admin, I want to assign and remove roles to/from members, so that I can control their permissions.

**Story Points:** 3
**Assigned To:** Backend-AI 1
**Dependencies:** US-5.1

## Acceptance Tests
- [ ] T1: Assign "Moderator" role to user — User immediately gains permissions
- [ ] T2: Remove "Moderator" role — Permissions revoked immediately
- [ ] T3: Admin assigns role higher than their own position — 403 Forbidden
"@

New-GHIssue -Title "US-5.3: Channel Permission Overrides" -Labels @("epic:5-permissions", "backend") -Milestone "S3: Core Messaging + Threads + Permissions (Weeks 5-6)" -Body @"
**Story:** As a server admin, I want to override role permissions per channel, so that specific channels have custom access rules.

**Story Points:** 5
**Assigned To:** Backend-AI 2
**Dependencies:** US-5.1

## Acceptance Tests
- [ ] T1: Deny ``SEND_MESSAGES`` for @everyone in #announcements — Regular members cannot post
- [ ] T2: Allow ``SEND_MESSAGES`` for "Moderator" role — Moderators can still post
- [ ] T3: Effective permission = server role + channel override — Computed correctly
- [ ] T4: Remove channel override — Channel reverts to server-level permissions
"@

New-GHIssue -Title "US-11.3: Thread View" -Labels @("epic:11-web-client", "frontend") -Milestone "S3: Core Messaging + Threads + Permissions (Weeks 5-6)" -Body @"
**Story:** As a user, I want to open a thread in a side panel and see its messages and summary, so that I can follow focused conversations.

**Story Points:** 5
**Assigned To:** Frontend-Web
**Dependencies:** US-3.5

## Acceptance Tests
- [ ] T1: Click "Start Thread" on a message — Thread created, side panel opens
- [ ] T2: Thread side panel shows messages + summary (if exists)
- [ ] T3: Post message in thread — Message appears, ``message_count`` updates
- [ ] T4: Close thread panel — Returns to main channel view
- [ ] T5: Thread with topic segments (50+ messages) — Collapsible sections
"@

New-GHIssue -Title "US-11.4: Presence & Typing Indicators" -Labels @("epic:11-web-client", "frontend") -Milestone "S3: Core Messaging + Threads + Permissions (Weeks 5-6)" -Body @"
**Story:** As a user, I want to see online/idle/offline status and typing indicators, so that I know who's active.

**Story Points:** 3
**Assigned To:** Frontend-Mobile
**Dependencies:** US-4.7, US-4.8

## Acceptance Tests
- [ ] T1: Member sidebar shows green/yellow/gray dots for online/idle/offline
- [ ] T2: User typing — "User is typing..." indicator appears
- [ ] T3: Multiple users typing — Shows all names
- [ ] T4: User stops typing for 8s — Indicator disappears
"@

# =============================================================================
# SPRINT 4
# =============================================================================

New-GHIssue -Title "US-4.6: File Attachments" -Labels @("epic:4-messaging", "backend") -Milestone "S4: M1 Complete - Core Messaging (Weeks 7-8)" -Body @"
**Story:** As a user, I want to attach files (images, documents) to messages, so that I can share content inline.

**Story Points:** 5
**Assigned To:** Backend-Msg 1
**Dependencies:** US-4.2

## Acceptance Tests
- [ ] T1: Upload a 2MB PNG — File stored, URL in ``attachments[]``, renders inline
- [ ] T2: Upload a 25MB file — Succeeds (max size)
- [ ] T3: Upload a 26MB file — 413 Payload Too Large
- [ ] T4: Upload an executable (.exe) — Blocked by type validation
- [ ] T5: File is virus-scanned before serving
"@

New-GHIssue -Title "US-4.8: Presence System" -Labels @("epic:4-messaging", "backend") -Milestone "S4: M1 Complete - Core Messaging (Weeks 7-8)" -Body @"
**Story:** As a user, I want to see who is online, idle, or offline in the server member list.

**Story Points:** 5
**Assigned To:** Backend-Msg 2
**Dependencies:** US-4.1

## Acceptance Tests
- [ ] T1: User logs in — Status ``online``, ``PRESENCE_UPDATE`` pushed
- [ ] T2: User idle for 5 minutes — Status ``idle``
- [ ] T3: User closes client / heartbeat timeout — Status ``offline`` within 60s
- [ ] T4: Server with > 10,000 members — Presence sent only for friends and visible sidebar members
- [ ] T5: Presence propagation latency < 500ms
"@

New-GHIssue -Title "US-4.9: Unread Tracking" -Labels @("epic:4-messaging", "backend") -Milestone "S4: M1 Complete - Core Messaging (Weeks 7-8)" -Body @"
**Story:** As a user, I want channels and threads to show unread message counts, so that I can see what's new.

**Story Points:** 5
**Assigned To:** Backend-Msg 2
**Dependencies:** US-4.2

## Acceptance Tests
- [ ] T1: User opens channel, reads all messages — ``lastReadId`` updated, unread count = 0
- [ ] T2: New message arrives in unviewed channel — Unread count increments, channel highlighted
- [ ] T3: User scrolls to bottom — Unread count clears
- [ ] T4: ``READY`` event includes accurate unread counts per channel
"@

New-GHIssue -Title "US-4.10: Message Ordering & Deduplication" -Labels @("epic:4-messaging", "backend") -Milestone "S4: M1 Complete - Core Messaging (Weeks 7-8)" -Body @"
**Story:** As a user, I want messages to always appear in the correct order, even under network jitter.

**Story Points:** 5
**Assigned To:** Backend-Msg 1
**Dependencies:** US-4.2

## Acceptance Tests
- [ ] T1: Two users send messages milliseconds apart — Consistent causal order on all clients
- [ ] T2: Client receives duplicate ``MESSAGE_CREATE`` — Deduplicates by message ID
- [ ] T3: Client reconnects and replays events — No duplicate messages
- [ ] T4: Scroll up to load history, scroll back down — Seamless merge, no gaps or duplicates
"@

New-GHIssue -Title "US-5.4: Permission Evaluation at Runtime" -Labels @("epic:5-permissions", "backend") -Milestone "S4: M1 Complete - Core Messaging (Weeks 7-8)" -Body @"
**Story:** As the Messaging Service, I want to evaluate permissions before every action, so that unauthorized actions are blocked.

**Story Points:** 5
**Assigned To:** Backend-AI 1
**Dependencies:** US-5.3

## Acceptance Tests
- [ ] T1: User sends message with ``SEND_MESSAGES`` — Succeeds
- [ ] T2: User sends message without ``SEND_MESSAGES`` — 403 Forbidden
- [ ] T3: User with ``ADMINISTRATOR`` — Bypasses all permission checks
- [ ] T4: Permission check latency < 5ms (cached)
- [ ] T5: Permission cache invalidated on role/override change
"@

New-GHIssue -Title "US-5.6: Permission-Aware API Responses" -Labels @("epic:5-permissions", "backend") -Milestone "S4: M1 Complete - Core Messaging (Weeks 7-8)" -Body @"
**Story:** As a user, I want the API to return only channels and content I have access to.

**Story Points:** 3
**Assigned To:** Backend-AI 1
**Dependencies:** US-5.4

## Acceptance Tests
- [ ] T1: GET server channels — User lacks ``VIEW_CHANNEL`` on #leadership — Not in response
- [ ] T2: Search results from #leadership — Not included for unauthorized user
- [ ] T3: Direct API call to a hidden channel — 404 Not Found (not 403)
"@

New-GHIssue -Title "US-3.6: Message Reactions" -Labels @("epic:3-server-channel", "backend") -Milestone "S4: M1 Complete - Core Messaging (Weeks 7-8)" -Body @"
**Story:** As a user, I want to add emoji reactions to messages.

**Story Points:** 3
**Assigned To:** Backend-AI 2
**Dependencies:** US-4.2

## Acceptance Tests
- [ ] T1: Add reaction — ``MESSAGE_REACTION_ADD`` event pushed
- [ ] T2: Remove own reaction — ``MESSAGE_REACTION_REMOVE`` event pushed
- [ ] T3: Multiple users react with same emoji — Count increments, list shows all reactors
- [ ] T4: User without ``ADD_REACTIONS`` permission — 403 Forbidden
"@

New-GHIssue -Title "US-3.7: Server Settings & AI Config" -Labels @("epic:3-server-channel", "backend") -Milestone "S4: M1 Complete - Core Messaging (Weeks 7-8)" -Body @"
**Story:** As a server owner, I want to configure server-level AI settings (toggle summarization, moderation, search, digest).

**Story Points:** 3
**Assigned To:** Backend-AI 2
**Dependencies:** US-3.1

## Acceptance Tests
- [ ] T1: Disable summarization server-wide — No summaries generated
- [ ] T2: Disable moderation server-wide — Messages not scanned
- [ ] T3: Re-enable a feature — Resumes processing new content (no backfill)
- [ ] T4: Non-owner attempts to change AI config — 403 Forbidden
"@

New-GHIssue -Title "US-11.5: File Uploads & Previews" -Labels @("epic:11-web-client", "frontend") -Milestone "S4: M1 Complete - Core Messaging (Weeks 7-8)" -Body @"
**Story:** As a user, I want to drag-and-drop or click-to-upload files, and see inline previews for images.

**Story Points:** 5
**Assigned To:** Frontend-Web
**Dependencies:** US-4.6

## Acceptance Tests
- [ ] T1: Drag image onto compose area — Upload preview shown
- [ ] T2: Click attach button and select file — Same flow
- [ ] T3: Image attachment — Inline thumbnail (click to expand)
- [ ] T4: Non-image attachment (PDF, ZIP) — File icon with name and download link
- [ ] T5: Upload progress indicator
"@

New-GHIssue -Title "US-11.11: WebSocket State Management" -Labels @("epic:11-web-client", "frontend") -Milestone "S4: M1 Complete - Core Messaging (Weeks 7-8)" -Body @"
**Story:** As a frontend developer, I want a robust local state store synced via WebSocket events with optimistic updates and deduplication.

**Story Points:** 8
**Assigned To:** Frontend-Mobile
**Dependencies:** US-4.1

## Acceptance Tests
- [ ] T1: Send message -> optimistic render -> server confirmation — No flicker
- [ ] T2: Server sends duplicate event — Message appears only once
- [ ] T3: WebSocket disconnects and reconnects — State consistent, no gaps
- [ ] T4: Switch between servers — State for inactive servers retained
- [ ] T5: Channel message window (max 200 in memory) — Older messages evicted, scroll-up loads history
"@

New-GHIssue -Title "US-2.5: TOTP Two-Factor Authentication" -Labels @("epic:2-identity", "backend") -Milestone "S4: M1 Complete - Core Messaging (Weeks 7-8)" -Body @"
**Story:** As a security-conscious user, I want to enable TOTP-based 2FA on my account.

**Story Points:** 5
**Assigned To:** Backend-Msg 1
**Dependencies:** US-2.2

## Acceptance Tests
- [ ] T1: Enable 2FA -> receive QR code + secret — User scans QR, confirms with valid code
- [ ] T2: Login with 2FA -> enter correct TOTP code — Login succeeds
- [ ] T3: Login with 2FA -> enter wrong TOTP code — 401
- [ ] T4: Disable 2FA with valid TOTP code + password confirmation — 2FA disabled
- [ ] T5: Server owner attempts to disable 2FA — Blocked
"@

# =============================================================================
# SPRINT 5
# =============================================================================

New-GHIssue -Title "US-6.1: AI Pipeline Service Scaffold" -Labels @("epic:6-ai-pipeline", "ai/ml") -Milestone "S5: AI Foundation Begins (Weeks 9-10)" -Body @"
**Story:** As a developer, I want the AI Pipeline service deployed with health checks, logging, and event bus integration.

**Story Points:** 5
**Assigned To:** Backend-AI 1
**Dependencies:** US-1.4

## Acceptance Tests
- [ ] T1: Service starts and responds to ``/health`` — 200 OK
- [ ] T2: Service subscribes to ``message.created`` events — Events received and logged
- [ ] T3: Service exposes internal gRPC/REST inference endpoint — Test request returns response (mock model)
"@

New-GHIssue -Title "US-6.2: Model Registry & Request Router" -Labels @("epic:6-ai-pipeline", "ai/ml") -Milestone "S5: AI Foundation Begins (Weeks 9-10)" -Body @"
**Story:** As the AI Pipeline, I want a model registry that maps inference requests to the appropriate model based on tier and task type.

**Story Points:** 8
**Assigned To:** Backend-AI 1
**Dependencies:** US-6.1

## Acceptance Tests
- [ ] T1: Submit real-time tier request — Routed to smallest/fastest model
- [ ] T2: Submit background tier request — Routed to largest/most capable model
- [ ] T3: Register a new model — Model appears in routing options without redeployment
- [ ] T4: Model becomes unhealthy — Requests reroute to fallback
- [ ] T5: Unrecognized task type — Returns error, does not crash
"@

New-GHIssue -Title "US-6.3: Embedding Generation Worker" -Labels @("epic:6-ai-pipeline", "ai/ml") -Milestone "S5: AI Foundation Begins (Weeks 9-10)" -Body @"
**Story:** As the AI Pipeline, I want to generate vector embeddings for every message asynchronously.

**Story Points:** 8
**Assigned To:** Backend-AI 2
**Dependencies:** US-6.1

## Acceptance Tests
- [ ] T1: ``message.created`` event fires — Embedding generated and stored within 10s
- [ ] T2: Embedding linked to message by ``message_id``
- [ ] T3: Burst of 1,000 messages in 10 seconds — All embeddings generated within 60s
- [ ] T4: Embedding model returns error — Message queued for retry
- [ ] T5: Embedding dimensions match configured model
"@

New-GHIssue -Title "US-6.4: Inference Cache" -Labels @("epic:6-ai-pipeline", "ai/ml") -Milestone "S5: AI Foundation Begins (Weeks 9-10)" -Body @"
**Story:** As the AI Pipeline, I want a cache layer that deduplicates identical or semantically similar inference requests.

**Story Points:** 5
**Assigned To:** Backend-AI 2
**Dependencies:** US-6.1

## Acceptance Tests
- [ ] T1: Submit identical query twice — Second served from cache
- [ ] T2: Submit semantically similar query (cosine > 0.95) — Cache hit
- [ ] T3: Submit distinct query — Cache miss, model invoked, result cached
- [ ] T4: Cache entry expires after TTL
- [ ] T5: Cache hit rate tracked as a metric
"@

New-GHIssue -Title "US-3.8: Per-Channel AI Config Override" -Labels @("epic:3-server-channel", "backend") -Milestone "S5: AI Foundation Begins (Weeks 9-10)" -Body @"
**Story:** As a server admin, I want to override AI settings per channel.

**Story Points:** 3
**Assigned To:** Backend-Msg 1
**Dependencies:** US-3.7

## Acceptance Tests
- [ ] T1: Disable summarization for #memes — No summaries in #memes, works elsewhere
- [ ] T2: Channel override takes precedence over server setting
- [ ] T3: Remove channel override — Falls back to server-level setting
"@

New-GHIssue -Title "US-5.5: AI-Specific Permission Flags" -Labels @("epic:5-permissions", "backend") -Milestone "S5: AI Foundation Begins (Weeks 9-10)" -Body @"
**Story:** As a server admin, I want granular control over AI features per channel and per user.

**Story Points:** 3
**Assigned To:** Backend-Msg 1
**Dependencies:** US-5.4

## Acceptance Tests
- [ ] T1: Set ``AI_SUMMARIES_ENABLED: false`` for #random — No summaries
- [ ] T2: User sets ``AI_KNOWLEDGE_BASE_OPT_OUT: true`` — Messages excluded from KB
- [ ] T3: User sets ``AI_DIGEST_ENABLED: false`` — No digests
- [ ] T4: AI permission flags default correctly — All ON for channels; opt-out OFF for users
"@

New-GHIssue -Title "US-13.2: Metrics & Dashboards" -Labels @("epic:13-observability", "backend") -Milestone "S5: AI Foundation Begins (Weeks 9-10)" -Body @"
**Story:** As an operator, I want dashboards showing request rate, error rate, latency, and saturation for every service.

**Story Points:** 5
**Assigned To:** Backend-Msg 2
**Dependencies:** US-13.1

## Acceptance Tests
- [ ] T1: Platform overview dashboard — All service health, latency p50/p95/p99, error rates
- [ ] T2: AI Pipeline dashboard — Tokens consumed, inference latency, cache hit rate, cost per request
- [ ] T3: Per-server dashboard — Message volume, AI usage, moderation stats
- [ ] T4: Dashboards auto-refresh (data < 60s stale)
"@

New-GHIssue -Title "US-12.1: Desktop Electron Wrapper" -Labels @("epic:12-desktop-mobile", "frontend") -Milestone "S5: AI Foundation Begins (Weeks 9-10)" -Body @"
**Story:** As a desktop user, I want a native desktop application that wraps the web client.

**Story Points:** 5
**Assigned To:** Frontend-Web
**Dependencies:** US-11.1

## Acceptance Tests
- [ ] T1: Launch desktop app — Web client loads in native window
- [ ] T2: Minimize to system tray — Notifications still delivered
- [ ] T3: OS-level push notification (Tier 1 mention)
- [ ] T4: Auto-update on new version
"@

New-GHIssue -Title "US-12.2: Mobile — Core Messaging" -Labels @("epic:12-desktop-mobile", "frontend") -Milestone "S5: AI Foundation Begins (Weeks 9-10)" -Body @"
**Story:** As a mobile user, I want to view servers/channels, send/receive messages, and participate in threads.

**Story Points:** 13
**Assigned To:** Frontend-Mobile
**Dependencies:** US-11.11

## Acceptance Tests
- [ ] T1: Server/channel navigation — Tab or drawer on mobile
- [ ] T2: Real-time messages via WebSocket
- [ ] T3: Send message — Optimistic render + server confirmation
- [ ] T4: Thread view — Opens in full-screen
- [ ] T5: Pull-to-refresh
- [ ] T6: Offline resilience — Cached messages visible offline, queued sends on reconnect
"@

# =============================================================================
# SPRINT 6
# =============================================================================

New-GHIssue -Title "US-6.5: Tiered Latency Enforcement" -Labels @("epic:6-ai-pipeline", "ai/ml") -Milestone "S6: M2 Complete - AI Foundation (Weeks 11-12)" -Body @"
**Story:** As the AI Pipeline, I want to enforce maximum latency per tier (real-time < 500ms, near-RT < 5s, background < 5min).

**Story Points:** 5
**Assigned To:** Backend-AI 1
**Dependencies:** US-6.2

## Acceptance Tests
- [ ] T1: Real-time request exceeds 500ms — Cancelled, silent fallback
- [ ] T2: Near-real-time request exceeds 5s — Timeout with "temporarily unavailable"
- [ ] T3: Background request exceeds 5min — Retry with backoff, skip after 3 failures
- [ ] T4: Latency percentiles per tier visible in metrics (p50, p95, p99)
"@

New-GHIssue -Title "US-6.6: Per-Server Cost Governor" -Labels @("epic:6-ai-pipeline", "ai/ml") -Milestone "S6: M2 Complete - AI Foundation (Weeks 11-12)" -Body @"
**Story:** As the AI Pipeline, I want to enforce a daily inference token budget per server.

**Story Points:** 5
**Assigned To:** Backend-AI 1
**Dependencies:** US-6.2

## Acceptance Tests
- [ ] T1: Server hits 100K token budget — Background tasks deferred, near-RT uses smaller models
- [ ] T2: Server at 50K of 100K — All features operate normally
- [ ] T3: Budget resets at midnight UTC
- [ ] T4: Token usage per server visible in admin dashboard
"@

New-GHIssue -Title "US-6.7: Token Usage Tracking & Metrics" -Labels @("epic:6-ai-pipeline", "ai/ml") -Milestone "S6: M2 Complete - AI Foundation (Weeks 11-12)" -Body @"
**Story:** As a platform operator, I want every inference request logged with input tokens, output tokens, model used, latency, and tier.

**Story Points:** 3
**Assigned To:** Backend-AI 2
**Dependencies:** US-6.2

## Acceptance Tests
- [ ] T1: Inference request completes — Log entry created with all required fields
- [ ] T2: Query token usage for server X in last 24 hours — Breakdown by feature
- [ ] T3: Cost alert triggers when daily spend exceeds budget by 20%
"@

New-GHIssue -Title "US-6.8: Graceful Degradation" -Labels @("epic:6-ai-pipeline", "ai/ml") -Milestone "S6: M2 Complete - AI Foundation (Weeks 11-12)" -Body @"
**Story:** As a user, I want the platform to work normally even when AI services are down.

**Story Points:** 5
**Assigned To:** Backend-AI 2
**Dependencies:** US-6.1

## Acceptance Tests
- [ ] T1: AI Pipeline completely down — Messages send and receive normally
- [ ] T2: AI Pipeline down — AI features show "temporarily unavailable"
- [ ] T3: AI Pipeline recovers — Features resume, background tasks process queued work
- [ ] T4: AI degradation visible in client — Subtle indicator (grayed-out AI icon)
"@

New-GHIssue -Title "US-13.3: SLO-Based Alerting" -Labels @("epic:13-observability", "backend") -Milestone "S6: M2 Complete - AI Foundation (Weeks 11-12)" -Body @"
**Story:** As an on-call engineer, I want alerts that fire when SLO burn rates indicate a risk of breaching targets.

**Story Points:** 5
**Assigned To:** Backend-Msg 1
**Dependencies:** US-13.2

## Acceptance Tests
- [ ] T1: Messaging latency exceeds p95 target for 5 minutes — Alert fires
- [ ] T2: AI Pipeline error rate exceeds 5% for 10 minutes — Alert fires
- [ ] T3: Daily AI cost exceeds budget by 20% — Cost alert fires
- [ ] T4: Alert delivered to on-call channel within 60s
"@

New-GHIssue -Title "US-13.4: Distributed Tracing" -Labels @("epic:13-observability", "backend") -Milestone "S6: M2 Complete - AI Foundation (Weeks 11-12)" -Body @"
**Story:** As an engineer debugging a latency issue, I want distributed tracing across the full request lifecycle.

**Story Points:** 5
**Assigned To:** Backend-Msg 1
**Dependencies:** US-13.1

## Acceptance Tests
- [ ] T1: Send a message -> view trace — Shows: client -> gateway -> messaging service -> event bus -> AI pipeline -> response
- [ ] T2: Each span includes service name, duration, and status
- [ ] T3: Trace for a search query — Shows full path
"@

New-GHIssue -Title "US-13.5: Rate Limiting" -Labels @("epic:13-observability", "backend") -Milestone "S6: M2 Complete - AI Foundation (Weeks 11-12)" -Body @"
**Story:** As the API Gateway, I want to enforce rate limits per user, per server, and per application.

**Story Points:** 5
**Assigned To:** Backend-Msg 2
**Dependencies:** US-2.6

## Acceptance Tests
- [ ] T1: User sends 100 messages/minute (exceeds limit) — 429 Too Many Requests
- [ ] T2: Rate limit headers in response — ``X-RateLimit-Limit``, ``X-RateLimit-Remaining``, ``X-RateLimit-Reset``
- [ ] T3: Slowmode on a channel (10s) — Max 1 message per 10s
- [ ] T4: Rate limits per user, not globally
"@

New-GHIssue -Title "US-11.10: AI Content Visual Treatment" -Labels @("epic:11-web-client", "frontend") -Milestone "S6: M2 Complete - AI Foundation (Weeks 11-12)" -Body @"
**Story:** As a user, I want AI-generated content to be visually distinct from human content.

**Story Points:** 3
**Assigned To:** Frontend-Web

## Acceptance Tests
- [ ] T1: AI thread summary — Distinct card with AI badge, different styling
- [ ] T2: Search synthesized answer — "AI Answer" label
- [ ] T3: Moderation notice — "Message removed by AI moderation" with distinct styling
- [ ] T4: AI content distinguishable without relying on color alone
"@

New-GHIssue -Title "US-12.3: Mobile — Push Notifications" -Labels @("epic:12-desktop-mobile", "frontend") -Milestone "S6: M2 Complete - AI Foundation (Weeks 11-12)" -Body @"
**Story:** As a mobile user, I want push notifications for Tier 1 events (mentions, replies).

**Story Points:** 5
**Assigned To:** Frontend-Mobile
**Dependencies:** US-12.2

## Acceptance Tests
- [ ] T1: @mention while app backgrounded — Push notification, tap opens message
- [ ] T2: @mention while app foregrounded on different channel — In-app banner
- [ ] T3: Notification settings (mute per server/channel) — Respected
- [ ] T4: Notification delivery latency < 5s
"@

# =============================================================================
# SPRINT 7
# =============================================================================

New-GHIssue -Title "US-7.1: Auto-Summary Trigger on Message Count" -Labels @("epic:7-summarization", "ai/ml") -Milestone "S7: Summarization + Search Begins (Weeks 13-14)" -Body @"
**Story:** As a user reading a thread, I want the thread to be automatically summarized when it exceeds 20 messages.

**Story Points:** 5
**Assigned To:** Backend-AI 1
**Dependencies:** US-6.2

## Acceptance Tests
- [ ] T1: Thread reaches 20 messages — ``ThreadSummary`` generated within 15s
- [ ] T2: Thread has 19 messages — No summary generated
- [ ] T3: Summary contains ``question``, ``key_points``, ``conclusion`` fields
- [ ] T4: Server has summarization disabled — No summary even at 20+ messages
"@

New-GHIssue -Title "US-7.2: Auto-Summary Trigger on Inactivity" -Labels @("epic:7-summarization", "ai/ml") -Milestone "S7: Summarization + Search Begins (Weeks 13-14)" -Body @"
**Story:** As a user, I want a thread to be summarized when conversation ends (10 minutes of inactivity).

**Story Points:** 3
**Assigned To:** Backend-AI 1
**Dependencies:** US-7.1

## Acceptance Tests
- [ ] T1: Thread with 25 messages, no activity for 10 minutes — Summary generated
- [ ] T2: Thread with 5 messages, no activity for 10 minutes — No summary (below minimum)
- [ ] T3: New message arrives at 9 minutes — Inactivity timer resets
"@

New-GHIssue -Title "US-7.3: On-Demand Summary" -Labels @("epic:7-summarization", "ai/ml") -Milestone "S7: Summarization + Search Begins (Weeks 13-14)" -Body @"
**Story:** As a user, I want to request a thread summary by @mentioning the AI or clicking a button.

**Story Points:** 3
**Assigned To:** Backend-AI 1
**Dependencies:** US-7.1

## Acceptance Tests
- [ ] T1: User types ``@AI summarize`` in thread — Summary generated within 10s
- [ ] T2: POST ``/threads/{id}/summary/request`` — Summary generated and returned
- [ ] T3: Request summary of 3-message thread — Summary generated (no minimum for on-demand)
- [ ] T4: Request summary in AI-disabled channel — 403
"@

New-GHIssue -Title "US-7.4: Summary Structure & Metadata" -Labels @("epic:7-summarization", "ai/ml") -Milestone "S7: Summarization + Search Begins (Weeks 13-14)" -Body @"
**Story:** As a user viewing a summary, I want it to show question, key points, conclusion, and action items with AI metadata.

**Story Points:** 5
**Assigned To:** Backend-Msg 1
**Dependencies:** US-7.1

## Acceptance Tests
- [ ] T1: Q&A thread — ``question`` field populated, ``conclusion`` contains the answer
- [ ] T2: Debate with action items — ``action_items[]`` populated
- [ ] T3: Summary includes ``model_used``, ``confidence``, ``source_message_range``
- [ ] T4: Summary visually marked as AI-generated in client
"@

New-GHIssue -Title "US-8.1: Search Index Setup" -Labels @("epic:8-search", "ai/ml") -Milestone "S7: Summarization + Search Begins (Weeks 13-14)" -Body @"
**Story:** As the Search Service, I want a dual-index (vector + keyword) per server, populated from the message stream.

**Story Points:** 8
**Assigned To:** Backend-AI 2
**Dependencies:** US-6.3

## Acceptance Tests
- [ ] T1: ``message.created`` — Message indexed in both indices within 30s
- [ ] T2: ``message.deleted`` — Message removed from both indices within 30s
- [ ] T3: ``message.updated`` — Old content replaced in both indices
- [ ] T4: Query vector index with embedding — Returns semantically similar messages
- [ ] T5: Query keyword index with exact phrase — Returns exact matches
"@

New-GHIssue -Title "US-8.2: Natural-Language Query Understanding" -Labels @("epic:8-search", "ai/ml") -Milestone "S7: Summarization + Search Begins (Weeks 13-14)" -Body @"
**Story:** As a user, I want to type a natural-language question and have it understood.

**Story Points:** 8
**Assigned To:** Backend-AI 2
**Dependencies:** US-8.1

## Acceptance Tests
- [ ] T1: "what was decided about the API migration?" — Intent: factual, entity: "API migration"
- [ ] T2: "show me discussions about performance last week" — Intent: temporal, date range extracted
- [ ] T3: "find messages where someone asked for help with GraphQL" — Intent: intent-based
- [ ] T4: "what's been discussed about the redesign?" — Intent: exploratory
"@

New-GHIssue -Title "US-8.3: Hybrid Retrieval (Vector + Keyword)" -Labels @("epic:8-search", "ai/ml") -Milestone "S7: Summarization + Search Begins (Weeks 13-14)" -Body @"
**Story:** As the Search Service, I want to combine vector similarity and keyword matching for retrieval.

**Story Points:** 5
**Assigned To:** Backend-Msg 2
**Dependencies:** US-8.1

## Acceptance Tests
- [ ] T1: Query "caching strategy" — Results include "caching", "cache", "memoization", "Redis"
- [ ] T2: Query for exact identifier "PRJ-1234" — Keyword index returns exact matches
- [ ] T3: Results ranked by RRF fusion — Scores from both indices combined
"@

New-GHIssue -Title "US-11.6: AI Summary Display" -Labels @("epic:11-web-client", "frontend") -Milestone "S7: Summarization + Search Begins (Weeks 13-14)" -Body @"
**Story:** As a user viewing a thread, I want the AI summary rendered as a structured card at the top.

**Story Points:** 5
**Assigned To:** Frontend-Web
**Dependencies:** US-7.1

## Acceptance Tests
- [ ] T1: Thread with summary — Card shows: question, key points, conclusion, action items
- [ ] T2: AI badge/label visible
- [ ] T3: "About this AI content" expandable — Model, confidence, source range
- [ ] T4: "Flag as inaccurate" button
- [ ] T5: Summary updates in real time via ``THREAD_SUMMARY_UPDATE`` event
"@

New-GHIssue -Title "US-11.7: Search UI" -Labels @("epic:11-web-client", "frontend") -Milestone "S7: Summarization + Search Begins (Weeks 13-14)" -Body @"
**Story:** As a user, I want a search bar for natural-language queries with synthesized results.

**Story Points:** 8
**Assigned To:** Frontend-Mobile
**Dependencies:** US-8.2

## Acceptance Tests
- [ ] T1: Type query and press Enter — Loading indicator, then synthesized answer with citations
- [ ] T2: Click a citation link — Navigates to source message
- [ ] T3: Toggle "Show raw results" — Paginated raw message list
- [ ] T4: No results — "No results found" message
- [ ] T5: Search respects current server context
- [ ] T6: Keyboard shortcut (Ctrl/Cmd + K) opens search modal
"@

# =============================================================================
# SPRINT 8
# =============================================================================

New-GHIssue -Title "US-7.5: Re-Summarization on Thread Update" -Labels @("epic:7-summarization", "ai/ml") -Milestone "S8: M3 Complete - Summarization + Search (Weeks 15-16)" -Body @"
**Story:** As a user, I want the summary to update when significant new messages are added.

**Story Points:** 5
**Assigned To:** Backend-AI 1
**Dependencies:** US-7.1

## Acceptance Tests
- [ ] T1: 3 new messages with no decision change — Summary version unchanged
- [ ] T2: New message reverses conclusion — Summary regenerated, ``version`` incremented
- [ ] T3: Previous summary version retained — GET ``/threads/{id}/summary?version=1``
- [ ] T4: ``THREAD_SUMMARY_UPDATE`` event pushed
"@

New-GHIssue -Title "US-7.6: User Feedback on Summaries" -Labels @("epic:7-summarization", "ai/ml") -Milestone "S8: M3 Complete - Summarization + Search (Weeks 15-16)" -Body @"
**Story:** As a thread participant, I want to flag a summary as inaccurate or edit it.

**Story Points:** 3
**Assigned To:** Backend-AI 1
**Dependencies:** US-7.4

## Acceptance Tests
- [ ] T1: "Flag as inaccurate" — Flag recorded in ``summary.feedback.flags[]``
- [ ] T2: Edit the summary conclusion — Edit recorded, displays edited version
- [ ] T3: Summary flagged 3+ times — Queued for re-generation
"@

New-GHIssue -Title "US-7.7: Topic Segmentation for Long Threads" -Labels @("epic:7-summarization", "ai/ml") -Milestone "S8: M3 Complete - Summarization + Search (Weeks 15-16)" -Body @"
**Story:** As a user reading a 50+ message thread, I want it split into collapsible topic segments.

**Story Points:** 5
**Assigned To:** Backend-AI 1
**Dependencies:** US-7.1

## Acceptance Tests
- [ ] T1: Thread with 60 messages spanning 3 topics — 3 segments returned with one-line headers
- [ ] T2: Client renders segments as collapsible sections
- [ ] T3: Thread with 40 messages — No segmentation (below 50-message threshold)
- [ ] T4: Segment anchors allow direct linking
"@

New-GHIssue -Title "US-8.4: Permission-Aware Search Filtering" -Labels @("epic:8-search", "ai/ml") -Milestone "S8: M3 Complete - Summarization + Search (Weeks 15-16)" -Body @"
**Story:** As a user, I want search results to only include messages from channels I have access to.

**Story Points:** 5
**Assigned To:** Backend-AI 2
**Dependencies:** US-8.1, US-5.4

## Acceptance Tests
- [ ] T1: User has access to 10 of 20 channels — Results only from accessible channels
- [ ] T2: Admin searches — Results from all channels
- [ ] T3: User gains access to new channel — Next search includes it
- [ ] T4: Synthesized answer never cites inaccessible channel messages
"@

New-GHIssue -Title "US-8.5: Answer Synthesis" -Labels @("epic:8-search", "ai/ml") -Milestone "S8: M3 Complete - Summarization + Search (Weeks 15-16)" -Body @"
**Story:** As a user, I want search to return a direct, synthesized answer to my question.

**Story Points:** 8
**Assigned To:** Backend-AI 2
**Dependencies:** US-8.2

## Acceptance Tests
- [ ] T1: Factual query — Synthesized answer with source citations
- [ ] T2: Exploratory query — Thematic summary with 3-5 bullet points linked to sources
- [ ] T3: No relevant results — "No results found" (not a hallucinated answer)
- [ ] T4: Inline source citations for each factual claim
- [ ] T5: "Show raw results" toggle
"@

New-GHIssue -Title "US-8.6: Authority-Weighted Ranking" -Labels @("epic:8-search", "ai/ml") -Milestone "S8: M3 Complete - Summarization + Search (Weeks 15-16)" -Body @"
**Story:** As a user, I want search results weighted by source authority (pinned > admin > regular).

**Story Points:** 3
**Assigned To:** Backend-Msg 1
**Dependencies:** US-8.3

## Acceptance Tests
- [ ] T1: Pinned message and casual message both match — Pinned ranks higher
- [ ] T2: Admin's message and new member's message both match — Admin ranks higher
- [ ] T3: Authority weights configurable per server
"@

New-GHIssue -Title "US-8.7: Recency Decay" -Labels @("epic:8-search", "ai/ml") -Milestone "S8: M3 Complete - Summarization + Search (Weeks 15-16)" -Body @"
**Story:** As a user, I want more recent results to rank slightly higher than old ones.

**Story Points:** 2
**Assigned To:** Backend-Msg 1
**Dependencies:** US-8.3

## Acceptance Tests
- [ ] T1: Two equally relevant messages, one from today, one from 6 months ago — Today's ranks higher
- [ ] T2: Pinned message from 6 months ago vs casual message from today — Pinned still ranks higher
- [ ] T3: Recency half-life configurable (default 30 days)
"@

New-GHIssue -Title "US-8.8: Search Performance" -Labels @("epic:8-search", "ai/ml") -Milestone "S8: M3 Complete - Summarization + Search (Weeks 15-16)" -Body @"
**Story:** As a user, I want search results to return within 5 seconds.

**Story Points:** 3
**Assigned To:** Backend-Msg 2
**Dependencies:** US-8.5

## Acceptance Tests
- [ ] T1: Search in server with 1M messages — First results < 2s, synthesized answer < 5s (p95)
- [ ] T2: Search in server with 100 messages — Results < 1s
- [ ] T3: 100 concurrent searches — All complete within 5s (p95)
"@

New-GHIssue -Title "US-12.4: Mobile — Search & Digest" -Labels @("epic:12-desktop-mobile", "frontend") -Milestone "S8: M3 Complete - Summarization + Search (Weeks 15-16)" -Body @"
**Story:** As a mobile user, I want to access search and my daily digest from the mobile app.

**Story Points:** 5
**Assigned To:** Frontend-Mobile
**Dependencies:** US-8.5, US-10.3

## Acceptance Tests
- [ ] T1: Search via top bar — Same natural-language search with synthesized answers
- [ ] T2: Digest accessible from tab or menu — Structured digest view with links
- [ ] T3: Digest query on mobile — Text input filters digest items
"@

# =============================================================================
# SPRINT 9
# =============================================================================

New-GHIssue -Title "US-9.1: Moderation Pipeline Integration" -Labels @("epic:9-moderation", "ai/ml") -Milestone "S9: Moderation Begins (Weeks 17-18)" -Body @"
**Story:** As the Moderation Service, I want to receive every ``message.created`` event and evaluate it for violations.

**Story Points:** 5
**Assigned To:** Backend-AI 1
**Dependencies:** US-6.2

## Acceptance Tests
- [ ] T1: Message in moderation-enabled channel — Processed within 2s
- [ ] T2: Message in moderation-disabled channel — Not processed
- [ ] T3: Worker crashes — Message retried via event bus redelivery
"@

New-GHIssue -Title "US-9.2: Tier 1 — Auto-Resolve" -Labels @("epic:9-moderation", "ai/ml") -Milestone "S9: Moderation Begins (Weeks 17-18)" -Body @"
**Story:** As a community member, I want clear-cut violations (slurs, spam, phishing) removed automatically.

**Story Points:** 8
**Assigned To:** Backend-AI 1
**Dependencies:** US-9.1

## Acceptance Tests
- [ ] T1: Known slur — Removed within 500ms, audit log entry, author notified
- [ ] T2: Obvious spam — Removed, classified as spam
- [ ] T3: Phishing link — Removed, classified as phishing
- [ ] T4: Auto-resolve confidence > 0.95 — No false positives in 500 known-clean messages
- [ ] T5: Author sees appeal button
"@

New-GHIssue -Title "US-9.3: Tier 2 — Flag-and-Hold" -Labels @("epic:9-moderation", "ai/ml") -Milestone "S9: Moderation Begins (Weeks 17-18)" -Body @"
**Story:** As a moderator, I want ambiguous messages held and queued for my review.

**Story Points:** 8
**Assigned To:** Backend-AI 2
**Dependencies:** US-9.1

## Acceptance Tests
- [ ] T1: Message with confidence 0.65 — Withheld, author sees "under review"
- [ ] T2: Message in dashboard with 10 surrounding messages, confidence, explanation
- [ ] T3: Moderator clicks "Approve" — Message delivered
- [ ] T4: Moderator clicks "Remove" — Message deleted, author notified
- [ ] T5: Moderation times out (> 2s) — Message delivered with background check
"@

New-GHIssue -Title "US-9.4: Moderation Case Model" -Labels @("epic:9-moderation", "ai/ml") -Milestone "S9: Moderation Begins (Weeks 17-18)" -Body @"
**Story:** As the Moderation Service, I want every decision recorded as a ``ModerationCase``.

**Story Points:** 3
**Assigned To:** Backend-AI 2
**Dependencies:** US-9.1

## Acceptance Tests
- [ ] T1: Tier 1 auto-resolve — Case with ``tier: auto_resolve``, ``status: resolved``
- [ ] T2: Tier 2 flag — Case with ``tier: flag_hold``, ``status: pending``
- [ ] T3: Moderator resolves — ``resolved_by``, ``resolution``, ``resolved_at`` populated
- [ ] T4: Cases immutable after resolution — 409 Conflict on update
"@

New-GHIssue -Title "US-9.7: Appeal Flow" -Labels @("epic:9-moderation", "backend") -Milestone "S9: Moderation Begins (Weeks 17-18)" -Body @"
**Story:** As a user whose message was removed, I want to appeal the decision.

**Story Points:** 3
**Assigned To:** Backend-Msg 1
**Dependencies:** US-9.2

## Acceptance Tests
- [ ] T1: Appeal auto-resolved removal — Case status ``appealed``, routed to Tier 2 queue
- [ ] T2: Moderator approves appeal — Message restored, author notified
- [ ] T3: Moderator upholds removal — Author notified removal stands
- [ ] T4: Appeal on Tier 2 case — Not allowed (only Tier 1 can be appealed)
"@

New-GHIssue -Title "US-9.9: Moderation Audit Log" -Labels @("epic:9-moderation", "backend") -Milestone "S9: Moderation Begins (Weeks 17-18)" -Body @"
**Story:** As a server owner, I want an immutable audit log of all moderation actions.

**Story Points:** 3
**Assigned To:** Backend-Msg 1
**Dependencies:** US-9.4

## Acceptance Tests
- [ ] T1: Tier 1 auto-resolve — Audit entry with message content (encrypted), action, confidence, timestamp
- [ ] T2: Tier 2 moderator action — Audit entry with moderator ID, action, feedback
- [ ] T3: Audit log is append-only — No edit/delete API
- [ ] T4: Audit log retained for 2 years — Entries archived, not deleted
"@

New-GHIssue -Title "US-11.8: Moderation Dashboard UI" -Labels @("epic:11-web-client", "frontend") -Milestone "S9: Moderation Begins (Weeks 17-18)" -Body @"
**Story:** As a moderator, I want a dedicated dashboard with case list, filtering, and one-click actions.

**Story Points:** 8
**Assigned To:** Frontend-Web
**Dependencies:** US-9.4

## Acceptance Tests
- [ ] T1: Navigate to dashboard — Case list with pending cases first
- [ ] T2: Click a case — Detail panel with flagged message, context, confidence, actions
- [ ] T3: One-click Approve/Remove/Warn/Timeout/Ban — Action executes, case resolved
- [ ] T4: Feedback buttons ("AI was correct" / "AI was wrong")
- [ ] T5: Dashboard only visible to users with ``VIEW_MODERATION``
"@

New-GHIssue -Title "US-12.5: Mobile — AI Content Display" -Labels @("epic:12-desktop-mobile", "frontend") -Milestone "S9: Moderation Begins (Weeks 17-18)" -Body @"
**Story:** As a mobile user, I want AI summaries, search answers, and moderation notices styled consistently with web.

**Story Points:** 3
**Assigned To:** Frontend-Mobile
**Dependencies:** US-11.10

## Acceptance Tests
- [ ] T1: Thread summary card on mobile — Same structure as web
- [ ] T2: Search synthesized answer on mobile — Same format with citations
- [ ] T3: AI content visually distinct — Badge/label present
"@

# =============================================================================
# SPRINT 10
# =============================================================================

New-GHIssue -Title "US-9.5: Moderator Dashboard — Case List" -Labels @("epic:9-moderation", "ai/ml") -Milestone "S10: M4 Complete - Moderation (Weeks 19-20)" -Body @"
**Story:** As a moderator, I want a dashboard showing all pending, resolved, and appealed cases.

**Story Points:** 5
**Assigned To:** Backend-AI 1
**Dependencies:** US-9.4

## Acceptance Tests
- [ ] T1: Dashboard loads 50 pending cases — Sorted by recency, within 2s
- [ ] T2: Filter by status (pending / resolved / appealed)
- [ ] T3: Filter by tier (Tier 1 / Tier 2)
- [ ] T4: Search cases by user or keyword
- [ ] T5: User without ``VIEW_MODERATION`` — 403
"@

New-GHIssue -Title "US-9.6: Moderator Dashboard — Case Detail & Actions" -Labels @("epic:9-moderation", "ai/ml") -Milestone "S10: M4 Complete - Moderation (Weeks 19-20)" -Body @"
**Story:** As a moderator, I want to see a flagged message with full context and take one-click actions.

**Story Points:** 5
**Assigned To:** Backend-AI 1
**Dependencies:** US-9.5

## Acceptance Tests
- [ ] T1: Click pending case — Flagged message, 10 surrounding, AI confidence, explanation, author history
- [ ] T2: "Approve" — Message delivered, case resolved
- [ ] T3: "Remove" — Message deleted, author notified
- [ ] T4: "Warn" — Warning DM sent, case resolved
- [ ] T5: "Timeout" — User muted, case resolved
- [ ] T6: "Ban" — User banned, case resolved
- [ ] T7: Moderator feedback recorded — Feeds norm calibration
"@

New-GHIssue -Title "US-9.8: Community Norm Calibration (Seed)" -Labels @("epic:9-moderation", "ai/ml") -Milestone "S10: M4 Complete - Moderation (Weeks 19-20)" -Body @"
**Story:** As the Moderation Service, I want a per-server norm model that adjusts based on moderator feedback.

**Story Points:** 8
**Assigned To:** Backend-AI 2
**Dependencies:** US-9.2, US-9.3

## Acceptance Tests
- [ ] T1: 10 "AI was wrong" overrides — Norm model adjusts, similar content flagged with lower confidence
- [ ] T2: Platform-universal violations (CSAM, threats, doxxing) always flagged at max confidence
- [ ] T3: Norm model recalibrates nightly
- [ ] T4: Calibration history logged and reversible
"@

New-GHIssue -Title "US-13.6: Security Hardening" -Labels @("epic:13-observability", "backend") -Milestone "S10: M4 Complete - Moderation (Weeks 19-20)" -Body @"
**Story:** As a security engineer, I want TLS 1.3 everywhere, input validation, encrypted storage, and abuse prevention.

**Story Points:** 8
**Assigned To:** Backend-Msg 1

## Acceptance Tests
- [ ] T1: All client-server traffic uses TLS 1.3 — A+ SSL Labs rating
- [ ] T2: All service-to-service traffic uses TLS
- [ ] T3: XSS payload in message — Sanitized, script does not execute
- [ ] T4: SQL injection in API parameter — Rejected, no DB impact
- [ ] T5: Moderation content encrypted at rest
- [ ] T6: Secrets pulled from centralized secrets manager
"@

New-GHIssue -Title "US-13.7: GDPR Data Export & Deletion" -Labels @("epic:13-observability", "backend") -Milestone "S10: M4 Complete - Moderation (Weeks 19-20)" -Body @"
**Story:** As a user, I want to export all my data and request account deletion.

**Story Points:** 5
**Assigned To:** Backend-Msg 2
**Dependencies:** US-2.1

## Acceptance Tests
- [ ] T1: Request data export — Full JSON export within 72 hours
- [ ] T2: Export includes messages, profile, notification preferences, KB contributions
- [ ] T3: Request account deletion — Anonymized within 30 days
- [ ] T4: After deletion, messages show "Deleted User" as author
- [ ] T5: KB entries from deleted user flagged for review
"@

New-GHIssue -Title "US-11.12: Accessibility Compliance" -Labels @("epic:11-web-client", "frontend") -Milestone "S10: M4 Complete - Moderation (Weeks 19-20)" -Body @"
**Story:** As a user with accessibility needs, I want the web client to meet WCAG 2.1 AA standards.

**Story Points:** 5
**Assigned To:** Frontend-Mobile

## Acceptance Tests
- [ ] T1: Navigate all interactive elements with keyboard only — All reachable, focus visible
- [ ] T2: Screen reader announces messages, summaries, notifications — Proper ARIA attributes
- [ ] T3: Color contrast ratios meet AA (4.5:1 normal, 3:1 large)
- [ ] T4: AI content labels perceivable without color
- [ ] T5: Automated accessibility audit — 0 critical or serious violations
"@

# =============================================================================
# SPRINT 11
# =============================================================================

New-GHIssue -Title "US-10.1: Notification Classification Pipeline" -Labels @("epic:10-notifications", "ai/ml") -Milestone "S11: Digest + Polish Begins (Weeks 21-22)" -Body @"
**Story:** As the Notification Service, I want to classify every message as Tier 1 (immediate), Tier 2 (digest), or Tier 3 (silent).

**Story Points:** 5
**Assigned To:** Backend-AI 1
**Dependencies:** US-6.2

## Acceptance Tests
- [ ] T1: User is @mentioned — Tier 1 (immediate push)
- [ ] T2: User's message is replied to — Tier 1
- [ ] T3: Message matches high-priority keyword — Tier 1
- [ ] T4: Moderate relevance — Tier 2 (included in digest)
- [ ] T5: Low relevance — Tier 3 (silent)
"@

New-GHIssue -Title "US-10.2: Notification Profile & Relevance Scoring" -Labels @("epic:10-notifications", "ai/ml") -Milestone "S11: Digest + Polish Begins (Weeks 21-22)" -Body @"
**Story:** As a user, I want the platform to learn what's relevant to me over time.

**Story Points:** 8
**Assigned To:** Backend-AI 1
**Dependencies:** US-10.1

## Acceptance Tests
- [ ] T1: New user gets default relevance threshold (0.5)
- [ ] T2: User consistently reads "deployment" messages — Future deployment messages score higher
- [ ] T3: Mark digest item "not relevant" — Similar items score lower
- [ ] T4: Mark digest item "relevant" — Similar items score higher
- [ ] T5: Profile visible at GET ``/users/@me/notifications/profile``
"@

New-GHIssue -Title "US-10.3: Daily Digest Generation" -Labels @("epic:10-notifications", "ai/ml") -Milestone "S11: Digest + Polish Begins (Weeks 21-22)" -Body @"
**Story:** As a user, I want a structured daily digest delivered on my first login.

**Story Points:** 8
**Assigned To:** Backend-AI 2
**Dependencies:** US-10.2

## Acceptance Tests
- [ ] T1: Login after 12 hours away — Digest available, ``DIGEST_READY`` event pushed
- [ ] T2: Contains: decisions, blockers, pending-for-user, notable discussions
- [ ] T3: Each item has one-line summary + source link
- [ ] T4: Items ranked by personal relevance
- [ ] T5: Limited to top 15 items (configurable)
- [ ] T6: User with ``AI_DIGEST_ENABLED: false`` — No digest
"@

New-GHIssue -Title "US-10.5: Notification Preferences" -Labels @("epic:10-notifications", "backend") -Milestone "S11: Digest + Polish Begins (Weeks 21-22)" -Body @"
**Story:** As a user, I want to configure notification preferences (digest frequency, keywords, starred contacts).

**Story Points:** 3
**Assigned To:** Backend-Msg 1
**Dependencies:** US-10.1

## Acceptance Tests
- [ ] T1: Set digest frequency to "hourly" — Digest generated every hour
- [ ] T2: Add "deployment" as high-priority keyword — Messages become Tier 1
- [ ] T3: Star a contact — Messages from starred contact become Tier 1
- [ ] T4: Remove keyword — Messages revert to normal scoring
"@

New-GHIssue -Title "US-10.7: Immediate Notification Delivery" -Labels @("epic:10-notifications", "backend") -Milestone "S11: Digest + Polish Begins (Weeks 21-22)" -Body @"
**Story:** As a user, I want Tier 1 notifications delivered as push notifications.

**Story Points:** 5
**Assigned To:** Backend-Msg 2
**Dependencies:** US-10.1

## Acceptance Tests
- [ ] T1: @mention while on different channel — Push notification, click navigates
- [ ] T2: @mention while active in same channel — No push (already seeing it)
- [ ] T3: @mention while offline (mobile) — Push delivered within 5s
- [ ] T4: Notification includes server name, channel name, author, preview
"@

New-GHIssue -Title "US-11.9: Digest UI" -Labels @("epic:11-web-client", "frontend") -Milestone "S11: Digest + Polish Begins (Weeks 21-22)" -Body @"
**Story:** As a user, I want a dedicated digest view with category filters and query capability.

**Story Points:** 5
**Assigned To:** Frontend-Web
**Dependencies:** US-10.3

## Acceptance Tests
- [ ] T1: Digest notification badge on login
- [ ] T2: Structured list: decisions, blockers, pending-for-me, notable — Each with summary + link
- [ ] T3: Click digest item — Navigates to source message/thread
- [ ] T4: Query bar at top — Type "deployment" -> filtered results
- [ ] T5: "Mark all caught up" button — Unreads cleared
"@

New-GHIssue -Title "US-10.4: Digest Query Interface" -Labels @("epic:10-notifications", "ai/ml") -Milestone "S11: Digest + Polish Begins (Weeks 21-22)" -Body @"
**Story:** As a user, I want to ask questions about my digest.

**Story Points:** 5
**Assigned To:** Frontend-Mobile
**Dependencies:** US-10.3

## Acceptance Tests
- [ ] T1: "did anyone mention deployment?" — Returns filtered digest items
- [ ] T2: "show me only blockers" — Returns blockers only
- [ ] T3: No matches — "No matching items in your current digest"
"@

# =============================================================================
# SPRINT 12
# =============================================================================

New-GHIssue -Title "US-10.6: Mark as Caught Up" -Labels @("epic:10-notifications", "backend") -Milestone "S12: M5 Complete - Digest + Polish (Weeks 23-24)" -Body @"
**Story:** As a user, I want to mark my digest as "caught up" and clear unread counts.

**Story Points:** 2
**Assigned To:** Backend-AI 1
**Dependencies:** US-10.3

## Acceptance Tests
- [ ] T1: "Mark all as caught up" — Unread counts cleared for digested channels
- [ ] T2: New messages after marking — New unread counts appear normally
- [ ] T3: Mark caught up without reading digest — Still clears counts
"@

New-GHIssue -Title "Polish: Summarization edge cases" -Labels @("epic:7-summarization", "polish") -Milestone "S12: M5 Complete - Digest + Polish (Weeks 23-24)" -Body @"
**Story Points:** 3
**Assigned To:** Backend-AI 1

Address edge cases in thread summarization: very short threads, threads with mostly media, threads with code blocks, multilingual threads, and rapid-fire conversation patterns.
"@

New-GHIssue -Title "Polish: Search accuracy tuning" -Labels @("epic:8-search", "polish") -Milestone "S12: M5 Complete - Digest + Polish (Weeks 23-24)" -Body @"
**Story Points:** 5
**Assigned To:** Backend-AI 2

Tune search accuracy: adjust RRF weights, recency decay parameters, authority weights, and embedding model selection based on beta feedback.
"@

New-GHIssue -Title "Polish: Moderation threshold tuning" -Labels @("epic:9-moderation", "polish") -Milestone "S12: M5 Complete - Digest + Polish (Weeks 23-24)" -Body @"
**Story Points:** 3
**Assigned To:** Backend-AI 2

Tune moderation thresholds based on false positive/negative rates from testing: adjust Tier 1 auto-resolve confidence threshold, Tier 2 flag threshold, and norm calibration parameters.
"@

New-GHIssue -Title "Polish: Client UX bug fixes" -Labels @("epic:11-web-client", "polish", "frontend") -Milestone "S12: M5 Complete - Digest + Polish (Weeks 23-24)" -Body @"
**Story Points:** 5
**Assigned To:** Frontend-Web

Fix UX bugs identified during testing: layout issues, state management edge cases, animation smoothness, and cross-browser compatibility.
"@

New-GHIssue -Title "Polish: Mobile UX bug fixes" -Labels @("epic:12-desktop-mobile", "polish", "frontend") -Milestone "S12: M5 Complete - Digest + Polish (Weeks 23-24)" -Body @"
**Story Points:** 5
**Assigned To:** Frontend-Mobile

Fix mobile UX bugs: touch target sizes, navigation transitions, offline mode edge cases, and platform-specific rendering issues.
"@

New-GHIssue -Title "Polish: Performance optimization" -Labels @("epic:13-observability", "polish", "backend") -Milestone "S12: M5 Complete - Digest + Polish (Weeks 23-24)" -Body @"
**Story Points:** 5
**Assigned To:** Backend-Msg 1

Optimize performance bottlenecks identified during load testing: database query optimization, caching strategies, WebSocket connection pooling, and event bus throughput.
"@

New-GHIssue -Title "Polish: API error message cleanup" -Labels @("epic:13-observability", "polish", "backend") -Milestone "S12: M5 Complete - Digest + Polish (Weeks 23-24)" -Body @"
**Story Points:** 3
**Assigned To:** Backend-Msg 2

Standardize API error responses across all services: consistent error codes, human-readable messages, and proper HTTP status codes. Remove any stack traces or internal details from production error responses.
"@

# =============================================================================
# SPRINT 13
# =============================================================================

New-GHIssue -Title "US-13.8: Launch Readiness Checklist" -Labels @("epic:13-observability", "launch") -Milestone "S13: M6 Launch (Weeks 25-26)" -Body @"
**Story:** As the engineering team, I want a verified launch readiness checklist.

**Story Points:** 5
**Assigned To:** All

## Acceptance Tests
- [ ] T1: Load test: 10,000 concurrent users, 5,000 messages/second — Latency < 100ms (p95), zero data loss
- [ ] T2: Chaos test: kill AI Pipeline — Messaging continues, AI shows "temporarily unavailable"
- [ ] T3: Chaos test: kill 1 of 3 DB replicas — Automatic failover, < 30s write unavailability
- [ ] T4: Incident response runbook exists for each failure mode
- [ ] T5: On-call rotation established (2 engineers primary/secondary)
- [ ] T6: Rollback procedure tested — < 2 minutes
- [ ] T7: All SLOs have corresponding alerts
- [ ] T8: Security scan passes — No critical or high vulnerabilities
"@

New-GHIssue -Title "Launch: Load Testing (10K concurrent, 5K msg/s)" -Labels @("epic:13-observability", "launch", "backend") -Milestone "S13: M6 Launch (Weeks 25-26)" -Body @"
**Story Points:** 5
**Assigned To:** Backend-Msg 1 + 2

Execute comprehensive load tests simulating 10,000 concurrent users and 5,000 messages/second. Verify all SLOs are met under load. Document results and any optimizations applied.
"@

New-GHIssue -Title "Launch: Chaos Testing (service failure scenarios)" -Labels @("epic:13-observability", "launch", "backend") -Milestone "S13: M6 Launch (Weeks 25-26)" -Body @"
**Story Points:** 5
**Assigned To:** Backend-AI 1 + 2

Execute chaos tests: kill AI Pipeline, kill DB replicas, kill event bus nodes, simulate network partitions. Verify graceful degradation and automatic recovery for each scenario.
"@

New-GHIssue -Title "Launch: Incident Response Runbook" -Labels @("epic:13-observability", "launch") -Milestone "S13: M6 Launch (Weeks 25-26)" -Body @"
**Story Points:** 3
**Assigned To:** Backend-Msg 1

Document incident response procedures for each failure mode: messaging outage, AI pipeline failure, database failover, event bus issues, security incidents. Include escalation paths and communication templates.
"@

New-GHIssue -Title "Launch: On-Call Rotation Setup" -Labels @("epic:13-observability", "launch") -Milestone "S13: M6 Launch (Weeks 25-26)" -Body @"
**Story Points:** 2
**Assigned To:** All

Establish on-call rotation with at least 2 engineers on primary/secondary. Configure PagerDuty (or equivalent) with alert routing, escalation policies, and schedule.
"@

New-GHIssue -Title "Launch: Final Security Scan" -Labels @("epic:13-observability", "launch") -Milestone "S13: M6 Launch (Weeks 25-26)" -Body @"
**Story Points:** 3
**Assigned To:** Backend-AI 1

Run comprehensive security scan: dependency vulnerability audit, infrastructure configuration review, penetration testing, and OWASP Top 10 verification. Remediate any critical or high findings.
"@

New-GHIssue -Title "Launch: Rollback Procedure Verification" -Labels @("epic:13-observability", "launch") -Milestone "S13: M6 Launch (Weeks 25-26)" -Body @"
**Story Points:** 2
**Assigned To:** Backend-Msg 2

Test production rollback procedure end-to-end. Verify previous version can be restored within 2 minutes. Document the rollback process and verify it works for each service independently.
"@

# --- Done! --------------------------------------------------------------------
Write-Host "`n=== Done! ===" -ForegroundColor Cyan
Write-Host "Repository: https://github.com/$repo" -ForegroundColor Green
Write-Host "Milestones (sprints): $($milestones.Count)" -ForegroundColor Green
Write-Host "Labels (epics + metadata): $($labels.Count)" -ForegroundColor Green
Write-Host "Issues (user stories + tasks): 101" -ForegroundColor Green
Write-Host "`nNext steps:" -ForegroundColor Yellow
Write-Host "  1. Visit https://github.com/$repo/milestones to see sprint planning"
Write-Host "  2. Visit https://github.com/$repo/issues to see all user stories"
Write-Host "  3. Use GitHub Projects to create a board view for sprint management"
