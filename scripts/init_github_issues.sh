#!/bin/bash
# =============================================================================
# AIcord -- GitHub Repository Initialization Script
# Creates repo, milestones (sprints), labels (epics), and all issues from backlog
# =============================================================================

set -e

# Use full path if gh isn't on PATH
if command -v gh &> /dev/null; then
    GH="gh"
elif [ -x "/c/Program Files/GitHub CLI/gh.exe" ]; then
    GH="/c/Program Files/GitHub CLI/gh.exe"
else
    echo "ERROR: GitHub CLI (gh) not found."
    exit 1
fi

REPO_NAME="AIcord"
REPO_DESC="AI-native community platform with real-time messaging, thread summarization, semantic search, and intelligent moderation"
VISIBILITY="--public"

# --- Preflight checks --------------------------------------------------------
echo ""
echo "=== AIcord GitHub Initialization ==="

if ! "$GH" auth status &> /dev/null; then
    echo "ERROR: Not authenticated with GitHub CLI. Run 'gh auth login' first."
    exit 1
fi

GH_USER=$("$GH" api user --jq '.login' 2>/dev/null)
echo "Authenticated as: $GH_USER"

REPO="$GH_USER/$REPO_NAME"

# --- Create Repository --------------------------------------------------------
echo ""
echo "--- Creating repository ---"

if "$GH" repo view "$REPO" --json name &> /dev/null; then
    echo "Repository $REPO already exists, using it."
else
    "$GH" repo create "$REPO_NAME" --description "$REPO_DESC" $VISIBILITY --clone=false
    echo "Created repository: $REPO"
fi

# --- Initialize git locally ---------------------------------------------------
echo ""
echo "--- Initializing local git repository ---"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_ROOT"

if [ ! -d ".git" ]; then
    git init
    git branch -M main
fi

if [ ! -f ".gitignore" ]; then
    cat > .gitignore << 'GITIGNORE'
node_modules/
.env
.env.*
!.env.example
dist/
build/
*.log
.DS_Store
Thumbs.db
GITIGNORE
fi

if [ ! -f "README.md" ]; then
    cat > README.md << 'README'
# AIcord

AI-native community platform with real-time messaging, thread summarization, semantic search, and intelligent moderation.

## Documentation

- [Vision Document](docs/vision.md)
- [Engineering Specification](docs/engineering-spec.md)
- [Product Backlog](docs/backlog.md)
README
fi

git add -A
git commit -m "Initial commit: project documentation and backlog" --allow-empty 2>/dev/null || true

REMOTE_URL="https://github.com/$REPO.git"
if git remote get-url origin &> /dev/null; then
    git remote set-url origin "$REMOTE_URL"
else
    git remote add origin "$REMOTE_URL"
fi
git push -u origin main 2>/dev/null || true

# --- Create Milestones --------------------------------------------------------
echo ""
echo "--- Creating milestones (sprints) ---"

create_milestone() {
    local title="$1"
    local description="$2"
    local existing
    existing=$("$GH" api "repos/$REPO/milestones" --paginate --jq ".[] | select(.title == \"$title\") | .number" 2>/dev/null || true)
    if [ -n "$existing" ]; then
        echo "  Milestone exists: $title (#$existing)"
        echo "$existing"
    else
        local num
        num=$("$GH" api "repos/$REPO/milestones" -X POST -f title="$title" -f description="$description" -f state="open" --jq '.number')
        echo "  Created milestone: $title (#$num)" >&2
        echo "$num"
    fi
}

# Capture milestone numbers
MS1=$(create_milestone "S1: Infrastructure Bootstrap (Weeks 1-2)" "All infrastructure provisioned. Dev environments working. Auth registration/login functional. Service template and logging standards established." 2>&1 | tee /dev/stderr | grep -oP '\d+$' | tail -1)
MS2=$(create_milestone "S2: Core Messaging Begins (Weeks 3-4)" "Users can register, login (email + OAuth), create/join servers, and send messages via WebSocket. Web client shell with basic messaging." 2>&1 | tee /dev/stderr | grep -oP '\d+$' | tail -1)
MS3=$(create_milestone "S3: Core Messaging + Threads + Permissions (Weeks 5-6)" "Full channel/thread CRUD. Edit/delete/reply messages. Role and permission system functional. Thread view in web client." 2>&1 | tee /dev/stderr | grep -oP '\d+$' | tail -1)
MS4=$(create_milestone "S4: M1 Complete - Core Messaging (Weeks 7-8)" "Milestone 1 complete. Full messaging: send/edit/delete/reply/react, file uploads, presence, unread tracking, permissions enforced. Web client fully functional." 2>&1 | tee /dev/stderr | grep -oP '\d+$' | tail -1)
MS5=$(create_milestone "S5: AI Foundation Begins (Weeks 9-10)" "AI Pipeline operational. Embeddings generated for all messages. Inference cache and model routing working. Desktop client shipping. Mobile messaging MVP started." 2>&1 | tee /dev/stderr | grep -oP '\d+$' | tail -1)
MS6=$(create_milestone "S6: M2 Complete - AI Foundation (Weeks 11-12)" "Milestone 2 complete. AI Pipeline fully operational with tiered latency, cost controls, graceful degradation. Monitoring/alerting/tracing/rate-limiting operational." 2>&1 | tee /dev/stderr | grep -oP '\d+$' | tail -1)
MS7=$(create_milestone "S7: Summarization + Search Begins (Weeks 13-14)" "Thread summarization working (auto + on-demand). Search indices populated. Query understanding parsing natural-language queries. Web client renders summaries." 2>&1 | tee /dev/stderr | grep -oP '\d+$' | tail -1)
MS8=$(create_milestone "S8: M3 Complete - Summarization + Search (Weeks 15-16)" "Milestone 3 complete. Full summarization and search with hybrid retrieval, answer synthesis, authority ranking, and permissions." 2>&1 | tee /dev/stderr | grep -oP '\d+$' | tail -1)
MS9=$(create_milestone "S9: Moderation Begins (Weeks 17-18)" "Moderation pipeline operational. Tier 1 auto-resolve and Tier 2 flag-and-hold working end-to-end. Appeal flow implemented. Dashboard UI started." 2>&1 | tee /dev/stderr | grep -oP '\d+$' | tail -1)
MS10=$(create_milestone "S10: M4 Complete - Moderation (Weeks 19-20)" "Milestone 4 complete. Full moderation: Tier 1 + 2, dashboard with actions, norm calibration, appeal flow, audit logs. Security hardening and GDPR compliance." 2>&1 | tee /dev/stderr | grep -oP '\d+$' | tail -1)
MS11=$(create_milestone "S11: Digest + Polish Begins (Weeks 21-22)" "Notification classification and relevance scoring working. Daily digest generation operational. Digest UI on web. Push notifications for Tier 1 events." 2>&1 | tee /dev/stderr | grep -oP '\d+$' | tail -1)
MS12=$(create_milestone "S12: M5 Complete - Digest + Polish (Weeks 23-24)" "Milestone 5 complete. All Phase 1 features polished. Edge cases handled. Performance optimized. UX refined across all clients." 2>&1 | tee /dev/stderr | grep -oP '\d+$' | tail -1)
MS13=$(create_milestone "S13: M6 Launch (Weeks 25-26)" "Launch. All readiness criteria verified. Load and chaos tests passed. Incident response operational. Public beta begins." 2>&1 | tee /dev/stderr | grep -oP '\d+$' | tail -1)

# --- Create Labels ------------------------------------------------------------
echo ""
echo "--- Creating labels ---"

create_label() {
    local name="$1" color="$2" desc="$3"
    if "$GH" label list --repo "$REPO" --search "$name" --json name --jq ".[].name" 2>/dev/null | grep -qx "$name"; then
        echo "  Label exists: $name"
    else
        "$GH" label create "$name" --repo "$REPO" --color "$color" --description "$desc" 2>/dev/null
        echo "  Created label: $name"
    fi
}

create_label "epic:1-infrastructure"  "0e8a16" "Epic 1: Infrastructure & DevOps Foundation"
create_label "epic:2-identity"        "1d76db" "Epic 2: Identity & Authentication"
create_label "epic:3-server-channel"  "5319e7" "Epic 3: Server & Channel Management"
create_label "epic:4-messaging"       "d93f0b" "Epic 4: Real-Time Messaging Engine"
create_label "epic:5-permissions"     "fbca04" "Epic 5: Permissions & Role System"
create_label "epic:6-ai-pipeline"     "006b75" "Epic 6: AI Inference Pipeline"
create_label "epic:7-summarization"   "b60205" "Epic 7: Thread Summarization"
create_label "epic:8-search"          "c5def5" "Epic 8: Semantic Search"
create_label "epic:9-moderation"      "d4c5f9" "Epic 9: AI Moderation (Tier 1 + 2)"
create_label "epic:10-notifications"  "bfdadc" "Epic 10: Notification & Digest Engine"
create_label "epic:11-web-client"     "f9d0c4" "Epic 11: Web Client"
create_label "epic:12-desktop-mobile" "c2e0c6" "Epic 12: Desktop & Mobile Clients"
create_label "epic:13-observability"  "fef2c0" "Epic 13: Observability, Security & Launch Readiness"
create_label "backend"                "0075ca" "Backend work"
create_label "frontend"              "e4e669" "Frontend work"
create_label "ai/ml"                  "7057ff" "AI/ML work"
create_label "polish"                 "ededed" "Polish / bug fix / tuning"
create_label "launch"                 "b60205" "Launch readiness"

# --- Helper: create issue -----------------------------------------------------
create_issue() {
    local title="$1"
    local milestone="$2"
    local body="$3"
    shift 3
    local label_args=()
    for label in "$@"; do
        label_args+=(--label "$label")
    done

    "$GH" issue create --repo "$REPO" --title "$title" --milestone "$milestone" --body "$body" "${label_args[@]}" > /dev/null 2>&1
    echo "  Created: $title"
    sleep 0.5
}

# --- Create Issues ------------------------------------------------------------
echo ""
echo "--- Creating issues (101 total) ---"

# =============================================================================
# SPRINT 1
# =============================================================================
echo ""
echo "Sprint 1..."

create_issue "US-1.1: Container Orchestration Setup" "$MS1" "**Story:** As a developer, I want a container orchestration cluster provisioned in at least two regions, so that all services can be deployed, scaled, and managed from day one.

**Story Points:** 8 | **Assigned To:** Backend-Msg 1

## Acceptance Tests
- [ ] T1: Deploy hello-world container to both regions -- responds to health checks in < 60s
- [ ] T2: Scale container from 1 to 3 replicas -- all healthy within 2 minutes
- [ ] T3: Kill a replica -- orchestrator replaces it within 30s
- [ ] T4: kubectl get nodes shows nodes in 2 distinct availability zones" \
    "epic:1-infrastructure" "backend"

create_issue "US-1.2: CI/CD Pipeline" "$MS1" "**Story:** As a developer, I want an automated CI/CD pipeline that builds, tests, and deploys every merged PR, so that code reaches staging within minutes and production within one manual approval.

**Story Points:** 8 | **Assigned To:** Backend-Msg 2

## Acceptance Tests
- [ ] T1: Push commit to main -- CI triggers within 30s, runs lint + unit tests + build
- [ ] T2: CI passes -- artifact pushed to registry and deployed to staging
- [ ] T3: CI fails -- deploy blocked, PR author notified
- [ ] T4: Approve production deploy -- zero-downtime rolling update
- [ ] T5: Rollback production -- previous version restored within 2 minutes" \
    "epic:1-infrastructure" "backend"

create_issue "US-1.3: Data Store Provisioning" "$MS1" "**Story:** As a developer, I want the primary relational DB, document store, vector store, cache layer, and object storage provisioned and accessible from all services.

**Story Points:** 8 | **Assigned To:** Backend-AI 1

## Acceptance Tests
- [ ] T1: Write/read row to relational DB -- round-trip < 10ms
- [ ] T2: Write/read document to document store -- round-trip < 15ms
- [ ] T3: Insert/query vector in vector store -- ANN query returns inserted vector as top result
- [ ] T4: Set/get key in cache layer -- round-trip < 5ms
- [ ] T5: Upload/download 1MB file to object storage -- round-trip < 2s
- [ ] T6: Verify encryption at rest enabled for all stores" \
    "epic:1-infrastructure" "backend"

create_issue "US-1.4: Event Bus Setup" "$MS1" "**Story:** As a developer, I want a message broker deployed and configured for pub/sub event delivery, so that services can communicate asynchronously from Sprint 2 onward.

**Story Points:** 5 | **Assigned To:** Backend-AI 2

## Acceptance Tests
- [ ] T1: Publish test event -- received by consumer within 100ms
- [ ] T2: Publish 10,000 events/second -- consumer processes all with < 1% loss
- [ ] T3: Consumer goes offline, comes back -- missed events replayed from offset
- [ ] T4: Create and destroy topics programmatically" \
    "epic:1-infrastructure" "backend"

create_issue "US-1.5: Development Environment Parity" "$MS1" "**Story:** As a developer, I want a local dev environment that mirrors staging (containerized services, same DB schemas, same event bus).

**Story Points:** 5 | **Assigned To:** Frontend-Web | **Deps:** US-1.1

## Acceptance Tests
- [ ] T1: Run make dev-up -- all services start locally within 3 minutes
- [ ] T2: Send test message through local Gateway -- persisted and event published
- [ ] T3: Local environment uses same DB migrations as staging -- zero schema diff" \
    "epic:1-infrastructure" "backend"

create_issue "US-1.6: Service Template & Boilerplate" "$MS1" "**Story:** As a developer, I want a standardized service template with health checks, structured logging, config management, and event bus integration, so new services can be scaffolded in < 30 minutes.

**Story Points:** 3 | **Assigned To:** Frontend-Mobile | **Deps:** US-1.1

## Acceptance Tests
- [ ] T1: Scaffold new service from template -- compiles, starts, responds to /health
- [ ] T2: Service emits structured JSON log on startup
- [ ] T3: Service reads config from environment variables
- [ ] T4: Service publishes event on event bus" \
    "epic:1-infrastructure" "backend"

create_issue "US-2.1: Email + Password Registration" "$MS1" "**Story:** As a new user, I want to register with my email and a password, so that I can create an account and access the platform.

**Story Points:** 5 | **Assigned To:** Backend-Msg 1 | **Deps:** US-1.3

## Acceptance Tests
- [ ] T1: Register with valid email and password (8+ chars, mixed case + number) -- 201, verification email sent
- [ ] T2: Register with already-used email -- 409 Conflict
- [ ] T3: Register with weak password -- 400 with requirements
- [ ] T4: Verify email via link -- account status = verified
- [ ] T5: Login before verification -- 403
- [ ] T6: Password stored as bcrypt hash (cost 12+)" \
    "epic:2-identity" "backend"

create_issue "US-2.2: Email + Password Login" "$MS1" "**Story:** As a registered user, I want to log in with my email and password, so that I receive an access token.

**Story Points:** 3 | **Assigned To:** Backend-Msg 1 | **Deps:** US-2.1

## Acceptance Tests
- [ ] T1: Login with correct credentials -- 200 with JWT (15-min TTL) and refresh token (30-day TTL)
- [ ] T2: Wrong password -- 401
- [ ] T3: Non-existent email -- 401 (no user enumeration)
- [ ] T4: JWT contains user_id, exp, iat -- no sensitive data" \
    "epic:2-identity" "backend"

create_issue "US-13.1: Structured Logging Across Services" "$MS1" "**Story:** As an operator, I want all services to emit structured JSON logs with correlation IDs for cross-system tracing.

**Story Points:** 5 | **Assigned To:** Backend-AI 1 | **Deps:** US-1.6

## Acceptance Tests
- [ ] T1: Send message end-to-end -- all services log with same correlation ID
- [ ] T2: Log entries include service name, timestamp, level, message
- [ ] T3: PII scrubbed from logs
- [ ] T4: Logs searchable in centralized logging system" \
    "epic:13-observability" "backend"

# =============================================================================
# SPRINT 2
# =============================================================================
echo "Sprint 2..."

create_issue "US-2.3: Token Refresh & Session Management" "$MS2" "**Story:** As a logged-in user, I want my session to persist seamlessly via token refresh.

**Story Points:** 5 | **Assigned To:** Backend-Msg 1 | **Deps:** US-2.2

## Acceptance Tests
- [ ] T1: /auth/refresh with valid refresh token -- new access token, refresh token rotated
- [ ] T2: Reuse rotated refresh token -- all sessions invalidated (theft detection)
- [ ] T3: Refresh after 30 days -- 401, must re-login
- [ ] T4: Logout -- refresh token revoked" \
    "epic:2-identity" "backend"

create_issue "US-2.4: OAuth Login (Google, GitHub)" "$MS2" "**Story:** As a user, I want to register/login via Google or GitHub.

**Story Points:** 5 | **Assigned To:** Backend-Msg 1 | **Deps:** US-2.2

## Acceptance Tests
- [ ] T1: Login with Google -- account created or logged in, tokens issued
- [ ] T2: Login with GitHub -- same as T1
- [ ] T3: OAuth email matches existing password account -- accounts linked
- [ ] T4: OAuth provider error -- clear error message, not stack trace" \
    "epic:2-identity" "backend"

create_issue "US-2.6: Gateway Authentication Middleware" "$MS2" "**Story:** As the API Gateway, I want to validate JWT tokens on every request and reject unauthenticated calls.

**Story Points:** 5 | **Assigned To:** Backend-Msg 2 | **Deps:** US-2.2

## Acceptance Tests
- [ ] T1: Valid Bearer token -- forwarded with X-User-Id header
- [ ] T2: Expired token -- 401
- [ ] T3: Malformed token -- 401
- [ ] T4: No Authorization header -- 401
- [ ] T5: Public endpoints (/auth/register, /auth/login) -- pass without token" \
    "epic:2-identity" "backend"

create_issue "US-2.7: User Profile CRUD" "$MS2" "**Story:** As a user, I want to view and edit my display name, avatar, and status.

**Story Points:** 3 | **Assigned To:** Backend-Msg 2 | **Deps:** US-2.1

## Acceptance Tests
- [ ] T1: GET /users/@me -- returns profile
- [ ] T2: PATCH /users/@me with new display name -- 200
- [ ] T3: Upload avatar < 5MB PNG/JPG -- URL updated, served via CDN
- [ ] T4: Upload avatar > 5MB -- 413
- [ ] T5: Set custom status (max 128 chars)" \
    "epic:2-identity" "backend"

create_issue "US-3.1: Create Server" "$MS2" "**Story:** As a user, I want to create a new server with a name and optional icon.

**Story Points:** 3 | **Assigned To:** Backend-AI 1 | **Deps:** US-1.3

## Acceptance Tests
- [ ] T1: POST /servers with name -- server created, creator is owner, default #general channel
- [ ] T2: Name < 2 chars -- 400
- [ ] T3: Name > 100 chars -- 400
- [ ] T4: Default ai_config with all AI features enabled" \
    "epic:3-server-channel" "backend"

create_issue "US-3.2: Join & Leave Server" "$MS2" "**Story:** As a user, I want to join a server via invite link and leave servers I've joined.

**Story Points:** 3 | **Assigned To:** Backend-AI 1 | **Deps:** US-3.1

## Acceptance Tests
- [ ] T1: Generate invite link -- unique code/URL
- [ ] T2: Use invite to join -- member added, member.joined event published
- [ ] T3: Expired invite -- 410 Gone
- [ ] T4: Leave server -- removed, member.left event published
- [ ] T5: Owner leaves without transferring ownership -- 400" \
    "epic:3-server-channel" "backend"

create_issue "US-4.1: WebSocket Connection Lifecycle" "$MS2" "**Story:** As a client, I want to establish, maintain, and recover a WebSocket connection to the Gateway.

**Story Points:** 8 | **Assigned To:** Backend-AI 2 | **Deps:** US-2.6

## Acceptance Tests
- [ ] T1: Open WSS with valid token -- READY event with user, servers, unread counts
- [ ] T2: Invalid token -- connection rejected with 4001 close code
- [ ] T3: HEARTBEAT every 30s -- connection stays alive
- [ ] T4: Miss 2 heartbeats -- server closes, client reconnects
- [ ] T5: Reconnect after drop -- missed events replayed from last seq
- [ ] T6: 2 clients (web + mobile) -- both receive events independently" \
    "epic:4-messaging" "backend"

create_issue "US-4.2: Send Message" "$MS2" "**Story:** As a user, I want to send a text message to a channel in real time.

**Story Points:** 5 | **Assigned To:** Backend-AI 2 | **Deps:** US-4.1

## Acceptance Tests
- [ ] T1: Send message -- persisted, MESSAGE_CREATE event pushed
- [ ] T2: Delivery within 100ms (p95)
- [ ] T3: Snowflake-style time-sortable ID
- [ ] T4: Message > 4,000 chars -- 400
- [ ] T5: No SEND_MESSAGES permission -- 403
- [ ] T6: @mention -- mentions array populated" \
    "epic:4-messaging" "backend"

create_issue "US-11.1: Application Shell & Navigation" "$MS2" "**Story:** As a user, I want a sidebar with servers, channel list, and main content area.

**Story Points:** 8 | **Assigned To:** Frontend-Web | **Deps:** US-2.6

## Acceptance Tests
- [ ] T1: Load app -- server list sidebar, channels for selected server, main content area
- [ ] T2: Click server -- channel list updates, first channel opens
- [ ] T3: Click channel -- messages load, channel highlighted
- [ ] T4: Unread indicators on channels
- [ ] T5: Responsive at 1024px+" \
    "epic:11-web-client" "frontend"

create_issue "US-11.2: Message List & Composition" "$MS2" "**Story:** As a user, I want to view messages in a scrollable feed and compose new messages.

**Story Points:** 8 | **Assigned To:** Frontend-Mobile | **Deps:** US-4.2

## Acceptance Tests
- [ ] T1: Messages render with author, avatar, timestamp, content
- [ ] T2: New WS message -- appended in real time, auto-scroll if at bottom
- [ ] T3: Scroll up -- auto-scroll disabled, 'New messages' indicator
- [ ] T4: Compose and send -- optimistic UI
- [ ] T5: Reply -- compose area shows reply preview
- [ ] T6: Edit own message -- inline edit
- [ ] T7: Delete own message" \
    "epic:11-web-client" "frontend"

# =============================================================================
# SPRINT 3
# =============================================================================
echo "Sprint 3..."

create_issue "US-3.3: Channel CRUD" "$MS3" "**Story:** As a server admin, I want to create, edit, reorder, and delete text channels.

**Story Points:** 5 | **Assigned To:** Backend-Msg 1 | **Deps:** US-3.1

## Acceptance Tests
- [ ] T1: Create channel 'backend-dev' -- visible to members with VIEW_CHANNEL
- [ ] T2: Edit name and topic -- CHANNEL_UPDATE event pushed
- [ ] T3: Reorder channels -- new order in GET response
- [ ] T4: Delete channel -- soft-deleted
- [ ] T5: Non-admin creates channel -- 403" \
    "epic:3-server-channel" "backend"

create_issue "US-3.4: Channel Categories" "$MS3" "**Story:** As a server admin, I want to group channels under named categories.

**Story Points:** 3 | **Assigned To:** Backend-Msg 1 | **Deps:** US-3.3

## Acceptance Tests
- [ ] T1: Create category 'Development' -- appears in channel list
- [ ] T2: Move channel into category -- category_id updated
- [ ] T3: Collapse category in client -- channels hidden
- [ ] T4: Delete category -- channels become uncategorized, not deleted" \
    "epic:3-server-channel" "backend"

create_issue "US-3.5: Thread Creation & Management" "$MS3" "**Story:** As a user, I want to start a thread from any message for focused conversation.

**Story Points:** 5 | **Assigned To:** Backend-Msg 2 | **Deps:** US-4.2

## Acceptance Tests
- [ ] T1: Create thread from message -- thread.created event published
- [ ] T2: Post in thread -- stored with thread_id, visible only in thread view
- [ ] T3: message_count updates accurately
- [ ] T4: Archive thread -- is_archived: true, no new messages
- [ ] T5: Lock thread -- is_locked: true, only admins post
- [ ] T6: last_activity updates on new message" \
    "epic:3-server-channel" "backend"

create_issue "US-4.3: Edit Message" "$MS3" "**Story:** As a message author, I want to edit my own message.

**Story Points:** 3 | **Assigned To:** Backend-Msg 2 | **Deps:** US-4.2

## Acceptance Tests
- [ ] T1: PATCH /messages/{id} -- content updated, is_edited: true, MESSAGE_UPDATE event
- [ ] T2: Non-author -- 403
- [ ] T3: Admin with MANAGE_MESSAGES -- succeeds" \
    "epic:4-messaging" "backend"

create_issue "US-4.4: Delete Message" "$MS3" "**Story:** As a message author or moderator, I want to delete a message.

**Story Points:** 3 | **Assigned To:** Backend-Msg 2 | **Deps:** US-4.2

## Acceptance Tests
- [ ] T1: Author deletes -- is_deleted: true, MESSAGE_DELETE event
- [ ] T2: Admin with MANAGE_MESSAGES -- succeeds
- [ ] T3: Non-author without permissions -- 403
- [ ] T4: message.deleted event published to Event Bus" \
    "epic:4-messaging" "backend"

create_issue "US-4.5: Message Replies" "$MS3" "**Story:** As a user, I want to reply to a specific message.

**Story Points:** 3 | **Assigned To:** Backend-Msg 1 | **Deps:** US-4.2

## Acceptance Tests
- [ ] T1: Send with reply_to -- renders as reply with parent preview
- [ ] T2: Reply to different channel -- 400
- [ ] T3: Parent deleted -- reply remains, preview shows 'Original message deleted'" \
    "epic:4-messaging" "backend"

create_issue "US-4.7: Typing Indicators" "$MS3" "**Story:** As a user, I want to see when others are typing.

**Story Points:** 2 | **Assigned To:** Backend-AI 2 | **Deps:** US-4.1

## Acceptance Tests
- [ ] T1: User A types -- User B receives TYPING_START event
- [ ] T2: No event for 8s -- typing indicator disappears
- [ ] T3: 5 users typing simultaneously -- all shown" \
    "epic:4-messaging" "backend"

create_issue "US-5.1: Role CRUD" "$MS3" "**Story:** As a server admin, I want to create, edit, and delete custom roles.

**Story Points:** 5 | **Assigned To:** Backend-AI 1 | **Deps:** US-3.1

## Acceptance Tests
- [ ] T1: Create role 'Moderator' with MANAGE_MESSAGES, VIEW_MODERATION
- [ ] T2: Edit role (add BAN_MEMBERS)
- [ ] T3: Delete role -- members revert to @everyone defaults
- [ ] T4: Roles have position for hierarchy
- [ ] T5: Non-admin -- 403" \
    "epic:5-permissions" "backend"

create_issue "US-5.2: Assign/Remove Roles" "$MS3" "**Story:** As a server admin, I want to assign and remove roles.

**Story Points:** 3 | **Assigned To:** Backend-AI 1 | **Deps:** US-5.1

## Acceptance Tests
- [ ] T1: Assign 'Moderator' -- user gains permissions immediately
- [ ] T2: Remove role -- permissions revoked immediately
- [ ] T3: Assign role higher than own position -- 403" \
    "epic:5-permissions" "backend"

create_issue "US-5.3: Channel Permission Overrides" "$MS3" "**Story:** As a server admin, I want to override role permissions per channel.

**Story Points:** 5 | **Assigned To:** Backend-AI 2 | **Deps:** US-5.1

## Acceptance Tests
- [ ] T1: Deny SEND_MESSAGES for @everyone in #announcements -- members cannot post
- [ ] T2: Allow SEND_MESSAGES for 'Moderator' -- moderators can still post
- [ ] T3: Effective permission = server role + channel override
- [ ] T4: Remove override -- reverts to server-level" \
    "epic:5-permissions" "backend"

create_issue "US-11.3: Thread View" "$MS3" "**Story:** As a user, I want to open a thread in a side panel.

**Story Points:** 5 | **Assigned To:** Frontend-Web | **Deps:** US-3.5

## Acceptance Tests
- [ ] T1: Click 'Start Thread' -- thread created, side panel opens
- [ ] T2: Shows messages + summary (if exists)
- [ ] T3: Post in thread -- message appears, count updates
- [ ] T4: Close panel -- returns to main view
- [ ] T5: 50+ message thread -- collapsible topic segments" \
    "epic:11-web-client" "frontend"

create_issue "US-11.4: Presence & Typing Indicators" "$MS3" "**Story:** As a user, I want to see online/idle/offline status and typing indicators.

**Story Points:** 3 | **Assigned To:** Frontend-Mobile | **Deps:** US-4.7, US-4.8

## Acceptance Tests
- [ ] T1: Member sidebar -- green/yellow/gray dots for online/idle/offline
- [ ] T2: Typing indicator appears for other members
- [ ] T3: Multiple users typing -- all names shown
- [ ] T4: Stop typing for 8s -- indicator disappears" \
    "epic:11-web-client" "frontend"

# =============================================================================
# SPRINT 4
# =============================================================================
echo "Sprint 4..."

create_issue "US-4.6: File Attachments" "$MS4" "**Story:** As a user, I want to attach files to messages.

**Story Points:** 5 | **Assigned To:** Backend-Msg 1 | **Deps:** US-4.2

## Acceptance Tests
- [ ] T1: Upload 2MB PNG -- stored, URL in attachments[], renders inline
- [ ] T2: Upload 25MB file -- succeeds (max)
- [ ] T3: Upload 26MB -- 413
- [ ] T4: Upload .exe -- blocked by type validation
- [ ] T5: Virus-scanned before serving" \
    "epic:4-messaging" "backend"

create_issue "US-4.8: Presence System" "$MS4" "**Story:** As a user, I want to see who is online, idle, or offline.

**Story Points:** 5 | **Assigned To:** Backend-Msg 2 | **Deps:** US-4.1

## Acceptance Tests
- [ ] T1: User logs in -- status online, PRESENCE_UPDATE pushed
- [ ] T2: Idle 5 minutes -- status idle
- [ ] T3: Client closes / heartbeat timeout -- offline within 60s
- [ ] T4: 10K+ member server -- presence only for friends and visible sidebar
- [ ] T5: Propagation latency < 500ms" \
    "epic:4-messaging" "backend"

create_issue "US-4.9: Unread Tracking" "$MS4" "**Story:** As a user, I want unread message counts per channel.

**Story Points:** 5 | **Assigned To:** Backend-Msg 2 | **Deps:** US-4.2

## Acceptance Tests
- [ ] T1: Read all messages -- lastReadId updated, count = 0
- [ ] T2: New message in unviewed channel -- count increments, channel highlighted
- [ ] T3: Scroll to bottom -- count clears
- [ ] T4: READY event includes accurate unread counts" \
    "epic:4-messaging" "backend"

create_issue "US-4.10: Message Ordering & Deduplication" "$MS4" "**Story:** As a user, I want messages in correct order even under network jitter.

**Story Points:** 5 | **Assigned To:** Backend-Msg 1 | **Deps:** US-4.2

## Acceptance Tests
- [ ] T1: Two users send ms apart -- consistent causal order
- [ ] T2: Duplicate MESSAGE_CREATE -- deduped by ID
- [ ] T3: Reconnect and replay -- no duplicates
- [ ] T4: Scroll up/down -- seamless merge, no gaps" \
    "epic:4-messaging" "backend"

create_issue "US-5.4: Permission Evaluation at Runtime" "$MS4" "**Story:** As the Messaging Service, I want to evaluate permissions before every action.

**Story Points:** 5 | **Assigned To:** Backend-AI 1 | **Deps:** US-5.3

## Acceptance Tests
- [ ] T1: Has SEND_MESSAGES -- succeeds
- [ ] T2: Lacks SEND_MESSAGES -- 403
- [ ] T3: ADMINISTRATOR -- bypasses all checks
- [ ] T4: Check latency < 5ms (cached)
- [ ] T5: Cache invalidated on role/override change" \
    "epic:5-permissions" "backend"

create_issue "US-5.6: Permission-Aware API Responses" "$MS4" "**Story:** As a user, I want the API to return only channels I have access to.

**Story Points:** 3 | **Assigned To:** Backend-AI 1 | **Deps:** US-5.4

## Acceptance Tests
- [ ] T1: Lacks VIEW_CHANNEL on #leadership -- not in response
- [ ] T2: Search results from restricted channel -- excluded
- [ ] T3: Direct API call to hidden channel -- 404 (not 403)" \
    "epic:5-permissions" "backend"

create_issue "US-3.6: Message Reactions" "$MS4" "**Story:** As a user, I want to add emoji reactions to messages.

**Story Points:** 3 | **Assigned To:** Backend-AI 2 | **Deps:** US-4.2

## Acceptance Tests
- [ ] T1: Add reaction -- MESSAGE_REACTION_ADD event
- [ ] T2: Remove reaction -- MESSAGE_REACTION_REMOVE event
- [ ] T3: Multiple users same emoji -- count increments
- [ ] T4: No ADD_REACTIONS permission -- 403" \
    "epic:3-server-channel" "backend"

create_issue "US-3.7: Server Settings & AI Config" "$MS4" "**Story:** As a server owner, I want to toggle AI features server-wide.

**Story Points:** 3 | **Assigned To:** Backend-AI 2 | **Deps:** US-3.1

## Acceptance Tests
- [ ] T1: Disable summarization -- no summaries generated
- [ ] T2: Disable moderation -- messages not scanned
- [ ] T3: Re-enable -- resumes for new content (no backfill)
- [ ] T4: Non-owner -- 403" \
    "epic:3-server-channel" "backend"

create_issue "US-11.5: File Uploads & Previews" "$MS4" "**Story:** As a user, I want drag-and-drop file uploads with inline image previews.

**Story Points:** 5 | **Assigned To:** Frontend-Web | **Deps:** US-4.6

## Acceptance Tests
- [ ] T1: Drag image onto compose -- upload preview
- [ ] T2: Click attach button -- same flow
- [ ] T3: Image attachment -- inline thumbnail, click to expand
- [ ] T4: Non-image (PDF, ZIP) -- file icon + download link
- [ ] T5: Upload progress indicator" \
    "epic:11-web-client" "frontend"

create_issue "US-11.11: WebSocket State Management" "$MS4" "**Story:** As a frontend developer, I want robust local state synced via WebSocket with optimistic updates.

**Story Points:** 8 | **Assigned To:** Frontend-Mobile | **Deps:** US-4.1

## Acceptance Tests
- [ ] T1: Send message -- optimistic render, no flicker on confirmation
- [ ] T2: Duplicate event -- appears only once
- [ ] T3: Disconnect/reconnect -- state consistent, no gaps
- [ ] T4: Switch servers -- inactive state retained
- [ ] T5: 200 message window -- older evicted, scroll-up loads history" \
    "epic:11-web-client" "frontend"

create_issue "US-2.5: TOTP Two-Factor Authentication" "$MS4" "**Story:** As a security-conscious user, I want TOTP-based 2FA.

**Story Points:** 5 | **Assigned To:** Backend-Msg 1 | **Deps:** US-2.2

## Acceptance Tests
- [ ] T1: Enable 2FA -- QR code + secret, confirm with valid code
- [ ] T2: Login with correct TOTP -- succeeds
- [ ] T3: Wrong TOTP -- 401
- [ ] T4: Disable 2FA with TOTP + password -- disabled
- [ ] T5: Server owner cannot disable 2FA" \
    "epic:2-identity" "backend"

# =============================================================================
# SPRINT 5
# =============================================================================
echo "Sprint 5..."

create_issue "US-6.1: AI Pipeline Service Scaffold" "$MS5" "**Story:** As a developer, I want the AI Pipeline service deployed with health checks, logging, and event bus integration.

**Story Points:** 5 | **Assigned To:** Backend-AI 1 | **Deps:** US-1.4

## Acceptance Tests
- [ ] T1: /health returns 200 OK with version and status
- [ ] T2: Subscribes to message.created events
- [ ] T3: Internal gRPC/REST inference endpoint -- test request returns response" \
    "epic:6-ai-pipeline" "ai/ml"

create_issue "US-6.2: Model Registry & Request Router" "$MS5" "**Story:** As the AI Pipeline, I want a model registry that routes requests by tier and task type.

**Story Points:** 8 | **Assigned To:** Backend-AI 1 | **Deps:** US-6.1

## Acceptance Tests
- [ ] T1: Real-time tier -- routed to fastest model
- [ ] T2: Background tier -- routed to most capable model
- [ ] T3: Register new model -- available without redeployment
- [ ] T4: Unhealthy model -- auto-reroute to fallback
- [ ] T5: Unknown task type -- error, no crash" \
    "epic:6-ai-pipeline" "ai/ml"

create_issue "US-6.3: Embedding Generation Worker" "$MS5" "**Story:** As the AI Pipeline, I want to generate vector embeddings for every message asynchronously.

**Story Points:** 8 | **Assigned To:** Backend-AI 2 | **Deps:** US-6.1

## Acceptance Tests
- [ ] T1: message.created -- embedding stored in vector store within 10s
- [ ] T2: Embedding linked by message_id
- [ ] T3: 1,000 messages in 10s -- all embeddings within 60s
- [ ] T4: Model error -- queued for retry
- [ ] T5: Consistent dimensionality" \
    "epic:6-ai-pipeline" "ai/ml"

create_issue "US-6.4: Inference Cache" "$MS5" "**Story:** As the AI Pipeline, I want a cache that deduplicates identical or semantically similar requests.

**Story Points:** 5 | **Assigned To:** Backend-AI 2 | **Deps:** US-6.1

## Acceptance Tests
- [ ] T1: Identical query twice -- second from cache
- [ ] T2: Semantically similar (cosine > 0.95) -- cache hit
- [ ] T3: Distinct query -- cache miss, model invoked, cached
- [ ] T4: TTL expiry -- re-invokes model
- [ ] T5: Cache hit rate tracked" \
    "epic:6-ai-pipeline" "ai/ml"

create_issue "US-3.8: Per-Channel AI Config Override" "$MS5" "**Story:** As a server admin, I want to override AI settings per channel.

**Story Points:** 3 | **Assigned To:** Backend-Msg 1 | **Deps:** US-3.7

## Acceptance Tests
- [ ] T1: Disable summarization for #memes -- no summaries there, works elsewhere
- [ ] T2: Channel override takes precedence over server setting
- [ ] T3: Remove override -- falls back to server-level" \
    "epic:3-server-channel" "backend"

create_issue "US-5.5: AI-Specific Permission Flags" "$MS5" "**Story:** As a server admin, I want granular AI feature control per channel and user.

**Story Points:** 3 | **Assigned To:** Backend-Msg 1 | **Deps:** US-5.4

## Acceptance Tests
- [ ] T1: AI_SUMMARIES_ENABLED: false for #random -- no summaries
- [ ] T2: AI_KNOWLEDGE_BASE_OPT_OUT: true -- messages excluded from KB
- [ ] T3: AI_DIGEST_ENABLED: false -- no digests
- [ ] T4: Defaults: all ON for channels, opt-out OFF for users" \
    "epic:5-permissions" "backend"

create_issue "US-13.2: Metrics & Dashboards" "$MS5" "**Story:** As an operator, I want dashboards for request rate, error rate, latency, and AI metrics.

**Story Points:** 5 | **Assigned To:** Backend-Msg 2 | **Deps:** US-13.1

## Acceptance Tests
- [ ] T1: Platform overview -- all service health, latency p50/p95/p99, error rates
- [ ] T2: AI Pipeline dashboard -- tokens, inference latency, cache hit rate, cost
- [ ] T3: Per-server dashboard -- message volume, AI usage, moderation stats
- [ ] T4: Auto-refresh (< 60s stale)" \
    "epic:13-observability" "backend"

create_issue "US-12.1: Desktop Electron Wrapper" "$MS5" "**Story:** As a desktop user, I want a native app wrapping the web client.

**Story Points:** 5 | **Assigned To:** Frontend-Web | **Deps:** US-11.1

## Acceptance Tests
- [ ] T1: Launch -- web client in native window
- [ ] T2: Minimize to tray -- notifications still delivered
- [ ] T3: OS-level push for Tier 1 mentions
- [ ] T4: Auto-update on new version" \
    "epic:12-desktop-mobile" "frontend"

create_issue "US-12.2: Mobile -- Core Messaging" "$MS5" "**Story:** As a mobile user, I want to view servers/channels, send/receive messages, and use threads.

**Story Points:** 13 | **Assigned To:** Frontend-Mobile | **Deps:** US-11.11

## Acceptance Tests
- [ ] T1: Server/channel navigation via tab or drawer
- [ ] T2: Real-time messages via WebSocket
- [ ] T3: Send message -- optimistic render
- [ ] T4: Thread view -- full-screen
- [ ] T5: Pull-to-refresh
- [ ] T6: Offline resilience -- cached messages, queued sends" \
    "epic:12-desktop-mobile" "frontend"

# =============================================================================
# SPRINT 6
# =============================================================================
echo "Sprint 6..."

create_issue "US-6.5: Tiered Latency Enforcement" "$MS6" "**Story:** As the AI Pipeline, I want max latency enforced per tier (RT < 500ms, near-RT < 5s, background < 5min).

**Story Points:** 5 | **Assigned To:** Backend-AI 1 | **Deps:** US-6.2

## Acceptance Tests
- [ ] T1: Real-time > 500ms -- cancelled, silent fallback
- [ ] T2: Near-RT > 5s -- timeout, 'temporarily unavailable'
- [ ] T3: Background > 5min -- retry with backoff, skip after 3
- [ ] T4: Latency p50/p95/p99 per tier in metrics" \
    "epic:6-ai-pipeline" "ai/ml"

create_issue "US-6.6: Per-Server Cost Governor" "$MS6" "**Story:** As the AI Pipeline, I want daily inference token budgets per server.

**Story Points:** 5 | **Assigned To:** Backend-AI 1 | **Deps:** US-6.2

## Acceptance Tests
- [ ] T1: Budget hit -- background deferred, near-RT uses smaller models
- [ ] T2: Under budget -- all features normal
- [ ] T3: Budget resets at midnight UTC
- [ ] T4: Usage visible in admin dashboard" \
    "epic:6-ai-pipeline" "ai/ml"

create_issue "US-6.7: Token Usage Tracking & Metrics" "$MS6" "**Story:** As an operator, I want every inference logged with tokens, model, latency, tier.

**Story Points:** 3 | **Assigned To:** Backend-AI 2 | **Deps:** US-6.2

## Acceptance Tests
- [ ] T1: Inference completes -- log entry with all fields
- [ ] T2: Query usage for server X in 24h -- breakdown by feature
- [ ] T3: Cost alert at 120% of budget" \
    "epic:6-ai-pipeline" "ai/ml"

create_issue "US-6.8: Graceful Degradation" "$MS6" "**Story:** As a user, I want the platform to work normally when AI is down.

**Story Points:** 5 | **Assigned To:** Backend-AI 2 | **Deps:** US-6.1

## Acceptance Tests
- [ ] T1: AI Pipeline down -- messages work normally
- [ ] T2: AI features show 'temporarily unavailable'
- [ ] T3: AI recovers -- features resume, queued work processed
- [ ] T4: Subtle degradation indicator in client" \
    "epic:6-ai-pipeline" "ai/ml"

create_issue "US-13.3: SLO-Based Alerting" "$MS6" "**Story:** As an on-call engineer, I want alerts on SLO burn rate risks.

**Story Points:** 5 | **Assigned To:** Backend-Msg 1 | **Deps:** US-13.2

## Acceptance Tests
- [ ] T1: Messaging latency exceeds p95 for 5min -- alert
- [ ] T2: AI error rate > 5% for 10min -- alert
- [ ] T3: Daily AI cost > 120% budget -- alert
- [ ] T4: Alert delivered within 60s" \
    "epic:13-observability" "backend"

create_issue "US-13.4: Distributed Tracing" "$MS6" "**Story:** As an engineer, I want distributed tracing across the full request lifecycle.

**Story Points:** 5 | **Assigned To:** Backend-Msg 1 | **Deps:** US-13.1

## Acceptance Tests
- [ ] T1: Send message trace -- client > gateway > messaging > event bus > AI pipeline
- [ ] T2: Each span has service name, duration, status
- [ ] T3: Search query trace -- full path visible" \
    "epic:13-observability" "backend"

create_issue "US-13.5: Rate Limiting" "$MS6" "**Story:** As the Gateway, I want rate limits per user, server, and application.

**Story Points:** 5 | **Assigned To:** Backend-Msg 2 | **Deps:** US-2.6

## Acceptance Tests
- [ ] T1: 100 msg/min exceeded -- 429
- [ ] T2: Rate limit headers in response
- [ ] T3: Channel slowmode (10s) -- max 1 msg per 10s
- [ ] T4: Per-user limits, not global" \
    "epic:13-observability" "backend"

create_issue "US-11.10: AI Content Visual Treatment" "$MS6" "**Story:** As a user, I want AI content visually distinct from human content.

**Story Points:** 3 | **Assigned To:** Frontend-Web

## Acceptance Tests
- [ ] T1: AI summary -- distinct card with AI badge
- [ ] T2: Search answer -- 'AI Answer' label
- [ ] T3: Moderation notice -- distinct styling
- [ ] T4: Distinguishable without color alone (accessibility)" \
    "epic:11-web-client" "frontend"

create_issue "US-12.3: Mobile -- Push Notifications" "$MS6" "**Story:** As a mobile user, I want push notifications for mentions and replies.

**Story Points:** 5 | **Assigned To:** Frontend-Mobile | **Deps:** US-12.2

## Acceptance Tests
- [ ] T1: @mention while backgrounded -- push, tap opens message
- [ ] T2: @mention while foregrounded on different channel -- in-app banner
- [ ] T3: Mute settings respected
- [ ] T4: Delivery < 5s" \
    "epic:12-desktop-mobile" "frontend"

# =============================================================================
# SPRINT 7
# =============================================================================
echo "Sprint 7..."

create_issue "US-7.1: Auto-Summary Trigger on Message Count" "$MS7" "**Story:** As a user, I want threads auto-summarized when they exceed 20 messages.

**Story Points:** 5 | **Assigned To:** Backend-AI 1 | **Deps:** US-6.2

## Acceptance Tests
- [ ] T1: Thread reaches 20 messages -- ThreadSummary generated within 15s
- [ ] T2: 19 messages -- no summary
- [ ] T3: Summary has question, key_points, conclusion fields
- [ ] T4: Summarization disabled -- no summary even at 20+" \
    "epic:7-summarization" "ai/ml"

create_issue "US-7.2: Auto-Summary on Inactivity" "$MS7" "**Story:** As a user, I want threads summarized after 10 minutes of inactivity.

**Story Points:** 3 | **Assigned To:** Backend-AI 1 | **Deps:** US-7.1

## Acceptance Tests
- [ ] T1: 25 messages + 10min inactivity -- summary generated
- [ ] T2: 5 messages + 10min inactivity -- no summary (below minimum)
- [ ] T3: New message at 9min -- timer resets" \
    "epic:7-summarization" "ai/ml"

create_issue "US-7.3: On-Demand Summary" "$MS7" "**Story:** As a user, I want to request a summary via @AI or button.

**Story Points:** 3 | **Assigned To:** Backend-AI 1 | **Deps:** US-7.1

## Acceptance Tests
- [ ] T1: @AI summarize -- summary within 10s
- [ ] T2: POST /threads/{id}/summary/request -- summary returned
- [ ] T3: 3-message thread -- summary generated (no minimum for on-demand)
- [ ] T4: AI disabled channel -- 403" \
    "epic:7-summarization" "ai/ml"

create_issue "US-7.4: Summary Structure & Metadata" "$MS7" "**Story:** As a user, I want structured summaries with question, key points, conclusion, action items, and AI metadata.

**Story Points:** 5 | **Assigned To:** Backend-Msg 1 | **Deps:** US-7.1

## Acceptance Tests
- [ ] T1: Q&A thread -- question + conclusion fields populated
- [ ] T2: Debate with actions -- action_items[] populated
- [ ] T3: Includes model_used, confidence, source_message_range
- [ ] T4: Visually marked as AI-generated" \
    "epic:7-summarization" "ai/ml"

create_issue "US-8.1: Search Index Setup" "$MS7" "**Story:** As the Search Service, I want dual-index (vector + keyword) per server from message stream.

**Story Points:** 8 | **Assigned To:** Backend-AI 2 | **Deps:** US-6.3

## Acceptance Tests
- [ ] T1: message.created -- indexed in both within 30s
- [ ] T2: message.deleted -- removed from both within 30s
- [ ] T3: message.updated -- replaced in both
- [ ] T4: Vector query returns semantically similar messages
- [ ] T5: Keyword query returns exact phrase matches" \
    "epic:8-search" "ai/ml"

create_issue "US-8.2: Natural-Language Query Understanding" "$MS7" "**Story:** As a user, I want natural-language questions understood for search.

**Story Points:** 8 | **Assigned To:** Backend-AI 2 | **Deps:** US-8.1

## Acceptance Tests
- [ ] T1: 'what was decided about the API migration?' -- factual intent
- [ ] T2: 'discussions about performance last week' -- temporal intent, date range
- [ ] T3: 'messages where someone asked for help with GraphQL' -- intent-based
- [ ] T4: 'what's been discussed about the redesign?' -- exploratory" \
    "epic:8-search" "ai/ml"

create_issue "US-8.3: Hybrid Retrieval (Vector + Keyword)" "$MS7" "**Story:** As the Search Service, I want combined vector + keyword retrieval.

**Story Points:** 5 | **Assigned To:** Backend-Msg 2 | **Deps:** US-8.1

## Acceptance Tests
- [ ] T1: 'caching strategy' returns cache, memoization, Redis (semantic)
- [ ] T2: 'PRJ-1234' returns exact keyword matches
- [ ] T3: RRF fusion ranking combines both index scores" \
    "epic:8-search" "ai/ml"

create_issue "US-11.6: AI Summary Display" "$MS7" "**Story:** As a user, I want AI summary rendered as structured card in thread view.

**Story Points:** 5 | **Assigned To:** Frontend-Web | **Deps:** US-7.1

## Acceptance Tests
- [ ] T1: Summary card -- question, key points, conclusion, action items
- [ ] T2: AI badge/label visible
- [ ] T3: 'About this AI content' expandable
- [ ] T4: 'Flag as inaccurate' button
- [ ] T5: Real-time updates via THREAD_SUMMARY_UPDATE" \
    "epic:11-web-client" "frontend"

create_issue "US-11.7: Search UI" "$MS7" "**Story:** As a user, I want a search bar with natural-language queries and synthesized results.

**Story Points:** 8 | **Assigned To:** Frontend-Mobile | **Deps:** US-8.2

## Acceptance Tests
- [ ] T1: Type query + Enter -- loading, then synthesized answer with citations
- [ ] T2: Click citation -- navigates to source message
- [ ] T3: 'Show raw results' toggle
- [ ] T4: No results -- clear message
- [ ] T5: Results scoped to current server
- [ ] T6: Ctrl/Cmd+K opens search" \
    "epic:11-web-client" "frontend"

# =============================================================================
# SPRINT 8
# =============================================================================
echo "Sprint 8..."

create_issue "US-7.5: Re-Summarization on Thread Update" "$MS8" "**Story:** As a user, I want summaries to update when significant new messages arrive.

**Story Points:** 5 | **Assigned To:** Backend-AI 1 | **Deps:** US-7.1

## Acceptance Tests
- [ ] T1: 3 new messages, no decision change -- version unchanged
- [ ] T2: Conclusion reversed -- regenerated, version incremented
- [ ] T3: Previous version retained and queryable
- [ ] T4: THREAD_SUMMARY_UPDATE event pushed" \
    "epic:7-summarization" "ai/ml"

create_issue "US-7.6: User Feedback on Summaries" "$MS8" "**Story:** As a thread participant, I want to flag or edit inaccurate summaries.

**Story Points:** 3 | **Assigned To:** Backend-AI 1 | **Deps:** US-7.4

## Acceptance Tests
- [ ] T1: 'Flag as inaccurate' -- recorded in feedback.flags[]
- [ ] T2: Edit conclusion -- recorded in feedback.edits[], displayed
- [ ] T3: 3+ flags -- queued for re-generation" \
    "epic:7-summarization" "ai/ml"

create_issue "US-7.7: Topic Segmentation for Long Threads" "$MS8" "**Story:** As a user, I want 50+ message threads split into collapsible topic segments.

**Story Points:** 5 | **Assigned To:** Backend-AI 1 | **Deps:** US-7.1

## Acceptance Tests
- [ ] T1: 60 messages, 3 topics -- 3 segments with one-line headers
- [ ] T2: Client renders collapsible sections
- [ ] T3: 40 messages -- no segmentation (below threshold)
- [ ] T4: Segment anchors for direct linking" \
    "epic:7-summarization" "ai/ml"

create_issue "US-8.4: Permission-Aware Search Filtering" "$MS8" "**Story:** As a user, I want search results only from channels I can access.

**Story Points:** 5 | **Assigned To:** Backend-AI 2 | **Deps:** US-8.1, US-5.4

## Acceptance Tests
- [ ] T1: Access to 10/20 channels -- results from 10 only
- [ ] T2: Admin -- results from all
- [ ] T3: Gain new channel access -- included in next search
- [ ] T4: Synthesized answer never cites inaccessible channels" \
    "epic:8-search" "ai/ml"

create_issue "US-8.5: Answer Synthesis" "$MS8" "**Story:** As a user, I want synthesized answers, not raw message lists.

**Story Points:** 8 | **Assigned To:** Backend-AI 2 | **Deps:** US-8.2

## Acceptance Tests
- [ ] T1: Factual query -- synthesized answer with source citations
- [ ] T2: Exploratory -- thematic summary with 3-5 linked bullet points
- [ ] T3: No results -- 'No results found' (no hallucination)
- [ ] T4: Inline source citations
- [ ] T5: 'Show raw results' toggle" \
    "epic:8-search" "ai/ml"

create_issue "US-8.6: Authority-Weighted Ranking" "$MS8" "**Story:** As a user, I want results weighted by authority (pinned > admin > regular).

**Story Points:** 3 | **Assigned To:** Backend-Msg 1 | **Deps:** US-8.3

## Acceptance Tests
- [ ] T1: Pinned vs casual -- pinned ranks higher
- [ ] T2: Admin vs new member -- admin ranks higher
- [ ] T3: Weights configurable per server" \
    "epic:8-search" "ai/ml"

create_issue "US-8.7: Recency Decay" "$MS8" "**Story:** As a user, I want recent results ranked higher (unless old ones are authoritative).

**Story Points:** 2 | **Assigned To:** Backend-Msg 1 | **Deps:** US-8.3

## Acceptance Tests
- [ ] T1: Equal relevance -- today's ranks higher than 6 months ago
- [ ] T2: Pinned 6mo ago vs casual today -- pinned still higher
- [ ] T3: Configurable half-life (default 30 days)" \
    "epic:8-search" "ai/ml"

create_issue "US-8.8: Search Performance" "$MS8" "**Story:** As a user, I want search results within 5 seconds.

**Story Points:** 3 | **Assigned To:** Backend-Msg 2 | **Deps:** US-8.5

## Acceptance Tests
- [ ] T1: 1M messages -- first results < 2s, synthesis < 5s (p95)
- [ ] T2: 100 messages -- results < 1s
- [ ] T3: 100 concurrent searches -- all < 5s (p95)" \
    "epic:8-search" "ai/ml"

create_issue "US-12.4: Mobile -- Search & Digest" "$MS8" "**Story:** As a mobile user, I want search and digest access.

**Story Points:** 5 | **Assigned To:** Frontend-Mobile | **Deps:** US-8.5, US-10.3

## Acceptance Tests
- [ ] T1: Search via top bar -- synthesized answers
- [ ] T2: Digest from tab/menu -- structured view with links
- [ ] T3: Digest query on mobile" \
    "epic:12-desktop-mobile" "frontend"

# =============================================================================
# SPRINT 9
# =============================================================================
echo "Sprint 9..."

create_issue "US-9.1: Moderation Pipeline Integration" "$MS9" "**Story:** As the Moderation Service, I want to evaluate every message.created for violations.

**Story Points:** 5 | **Assigned To:** Backend-AI 1 | **Deps:** US-6.2

## Acceptance Tests
- [ ] T1: Moderation-enabled channel -- processed within 2s
- [ ] T2: Moderation-disabled channel -- not processed
- [ ] T3: Worker crash -- retried via event bus" \
    "epic:9-moderation" "ai/ml"

create_issue "US-9.2: Tier 1 -- Auto-Resolve" "$MS9" "**Story:** As a community member, I want clear violations removed automatically.

**Story Points:** 8 | **Assigned To:** Backend-AI 1 | **Deps:** US-9.1

## Acceptance Tests
- [ ] T1: Known slur -- removed within 500ms, audit log, author notified
- [ ] T2: Obvious spam -- removed, classified
- [ ] T3: Phishing link -- removed, classified
- [ ] T4: Confidence > 0.95 -- no false positives in 500 clean messages
- [ ] T5: Author sees appeal button" \
    "epic:9-moderation" "ai/ml"

create_issue "US-9.3: Tier 2 -- Flag-and-Hold" "$MS9" "**Story:** As a moderator, I want ambiguous messages held for review.

**Story Points:** 8 | **Assigned To:** Backend-AI 2 | **Deps:** US-9.1

## Acceptance Tests
- [ ] T1: Confidence 0.65 -- withheld, author sees 'under review'
- [ ] T2: Dashboard shows message + 10 surrounding + confidence + explanation
- [ ] T3: Approve -- message delivered
- [ ] T4: Remove -- deleted, author notified
- [ ] T5: Timeout > 2s -- delivered with background check" \
    "epic:9-moderation" "ai/ml"

create_issue "US-9.4: Moderation Case Model" "$MS9" "**Story:** As the Moderation Service, I want every decision recorded as a ModerationCase.

**Story Points:** 3 | **Assigned To:** Backend-AI 2 | **Deps:** US-9.1

## Acceptance Tests
- [ ] T1: Tier 1 -- case with tier: auto_resolve, status: resolved
- [ ] T2: Tier 2 -- case with tier: flag_hold, status: pending
- [ ] T3: Moderator resolves -- resolved_by, resolution, resolved_at set
- [ ] T4: Immutable after resolution -- 409 on update" \
    "epic:9-moderation" "ai/ml"

create_issue "US-9.7: Appeal Flow" "$MS9" "**Story:** As a user whose message was removed, I want to appeal.

**Story Points:** 3 | **Assigned To:** Backend-Msg 1 | **Deps:** US-9.2

## Acceptance Tests
- [ ] T1: Appeal auto-resolve -- status appealed, routed to Tier 2
- [ ] T2: Moderator approves appeal -- message restored
- [ ] T3: Moderator upholds -- author notified
- [ ] T4: Appeal Tier 2 case -- not allowed" \
    "epic:9-moderation" "backend"

create_issue "US-9.9: Moderation Audit Log" "$MS9" "**Story:** As a server owner, I want an immutable audit log of all moderation actions.

**Story Points:** 3 | **Assigned To:** Backend-Msg 1 | **Deps:** US-9.4

## Acceptance Tests
- [ ] T1: Tier 1 -- audit entry with encrypted content, action, confidence, timestamp
- [ ] T2: Tier 2 -- entry with moderator ID, action, feedback
- [ ] T3: Append-only -- no edit/delete API
- [ ] T4: Retained 2 years -- archived, not deleted" \
    "epic:9-moderation" "backend"

create_issue "US-11.8: Moderation Dashboard UI" "$MS9" "**Story:** As a moderator, I want a dashboard with case list, filtering, and one-click actions.

**Story Points:** 8 | **Assigned To:** Frontend-Web | **Deps:** US-9.4

## Acceptance Tests
- [ ] T1: Dashboard loads -- pending cases first
- [ ] T2: Click case -- detail with message, context, confidence, actions
- [ ] T3: Approve/Remove/Warn/Timeout/Ban -- executes, case resolved
- [ ] T4: AI feedback buttons
- [ ] T5: Only visible with VIEW_MODERATION" \
    "epic:11-web-client" "frontend"

create_issue "US-12.5: Mobile -- AI Content Display" "$MS9" "**Story:** As a mobile user, I want AI content styled consistently with web.

**Story Points:** 3 | **Assigned To:** Frontend-Mobile | **Deps:** US-11.10

## Acceptance Tests
- [ ] T1: Thread summary card -- same structure as web
- [ ] T2: Search answer -- same format with citations
- [ ] T3: AI badge/label present, accessible" \
    "epic:12-desktop-mobile" "frontend"

# =============================================================================
# SPRINT 10
# =============================================================================
echo "Sprint 10..."

create_issue "US-9.5: Moderator Dashboard -- Case List" "$MS10" "**Story:** As a moderator, I want to see all pending, resolved, and appealed cases.

**Story Points:** 5 | **Assigned To:** Backend-AI 1 | **Deps:** US-9.4

## Acceptance Tests
- [ ] T1: 50 pending cases -- sorted by recency, loads in 2s
- [ ] T2: Filter by status
- [ ] T3: Filter by tier
- [ ] T4: Search by user or keyword
- [ ] T5: No VIEW_MODERATION -- 403" \
    "epic:9-moderation" "ai/ml"

create_issue "US-9.6: Dashboard -- Case Detail & Actions" "$MS10" "**Story:** As a moderator, I want full context and one-click actions on cases.

**Story Points:** 5 | **Assigned To:** Backend-AI 1 | **Deps:** US-9.5

## Acceptance Tests
- [ ] T1: Click case -- message, 10 surrounding, confidence, explanation, history
- [ ] T2: Approve -- delivered, resolved
- [ ] T3: Remove -- deleted, author notified
- [ ] T4: Warn -- DM sent, resolved
- [ ] T5: Timeout -- muted, resolved
- [ ] T6: Ban -- banned, resolved
- [ ] T7: Feedback feeds norm calibration" \
    "epic:9-moderation" "ai/ml"

create_issue "US-9.8: Community Norm Calibration (Seed)" "$MS10" "**Story:** As the Moderation Service, I want per-server norm models adjusting on moderator feedback.

**Story Points:** 8 | **Assigned To:** Backend-AI 2 | **Deps:** US-9.2, US-9.3

## Acceptance Tests
- [ ] T1: 10 'AI was wrong' overrides -- norm adjusts
- [ ] T2: Platform-universal violations always max confidence
- [ ] T3: Nightly recalibration
- [ ] T4: Calibration history logged and reversible" \
    "epic:9-moderation" "ai/ml"

create_issue "US-13.6: Security Hardening" "$MS10" "**Story:** As a security engineer, I want TLS 1.3, input validation, encrypted storage, abuse prevention.

**Story Points:** 8 | **Assigned To:** Backend-Msg 1

## Acceptance Tests
- [ ] T1: All traffic TLS 1.3 -- A+ SSL Labs
- [ ] T2: Service-to-service TLS
- [ ] T3: XSS in message -- sanitized
- [ ] T4: SQL injection -- rejected
- [ ] T5: Moderation content encrypted at rest
- [ ] T6: Secrets from centralized manager" \
    "epic:13-observability" "backend"

create_issue "US-13.7: GDPR Data Export & Deletion" "$MS10" "**Story:** As a user, I want to export my data and request deletion.

**Story Points:** 5 | **Assigned To:** Backend-Msg 2 | **Deps:** US-2.1

## Acceptance Tests
- [ ] T1: Data export -- full JSON within 72 hours
- [ ] T2: Includes messages, profile, preferences, KB contributions
- [ ] T3: Account deletion -- anonymized within 30 days
- [ ] T4: Messages show 'Deleted User'
- [ ] T5: KB entries from deleted user flagged for review" \
    "epic:13-observability" "backend"

create_issue "US-11.12: Accessibility Compliance" "$MS10" "**Story:** As a user, I want WCAG 2.1 AA compliance.

**Story Points:** 5 | **Assigned To:** Frontend-Mobile

## Acceptance Tests
- [ ] T1: Full keyboard navigation
- [ ] T2: Screen reader support with ARIA
- [ ] T3: Color contrast meets AA (4.5:1/3:1)
- [ ] T4: AI labels perceivable without color
- [ ] T5: Automated audit -- 0 critical/serious violations" \
    "epic:11-web-client" "frontend"

# =============================================================================
# SPRINT 11
# =============================================================================
echo "Sprint 11..."

create_issue "US-10.1: Notification Classification Pipeline" "$MS11" "**Story:** As the Notification Service, I want to classify messages as Tier 1/2/3 per recipient.

**Story Points:** 5 | **Assigned To:** Backend-AI 1 | **Deps:** US-6.2

## Acceptance Tests
- [ ] T1: @mention -- Tier 1 (immediate push)
- [ ] T2: Reply to user's message -- Tier 1
- [ ] T3: High-priority keyword match -- Tier 1
- [ ] T4: Moderate relevance -- Tier 2 (digest)
- [ ] T5: Low relevance -- Tier 3 (silent)" \
    "epic:10-notifications" "ai/ml"

create_issue "US-10.2: Notification Profile & Relevance Scoring" "$MS11" "**Story:** As a user, I want the platform to learn what's relevant to me.

**Story Points:** 8 | **Assigned To:** Backend-AI 1 | **Deps:** US-10.1

## Acceptance Tests
- [ ] T1: New user default threshold 0.5
- [ ] T2: Reads 'deployment' messages often -- deployment scores higher
- [ ] T3: Mark 'not relevant' -- similar items score lower
- [ ] T4: Mark 'relevant' -- similar items score higher
- [ ] T5: GET /users/@me/notifications/profile returns weights" \
    "epic:10-notifications" "ai/ml"

create_issue "US-10.3: Daily Digest Generation" "$MS11" "**Story:** As a user, I want a structured daily digest on first login.

**Story Points:** 8 | **Assigned To:** Backend-AI 2 | **Deps:** US-10.2

## Acceptance Tests
- [ ] T1: Login after 12h -- digest ready, DIGEST_READY event
- [ ] T2: Contains decisions, blockers, pending-for-user, notable
- [ ] T3: Each item has summary + source link
- [ ] T4: Ranked by personal relevance
- [ ] T5: Top 15 items (configurable)
- [ ] T6: AI_DIGEST_ENABLED: false -- no digest" \
    "epic:10-notifications" "ai/ml"

create_issue "US-10.5: Notification Preferences" "$MS11" "**Story:** As a user, I want to configure digest frequency, keywords, starred contacts.

**Story Points:** 3 | **Assigned To:** Backend-Msg 1 | **Deps:** US-10.1

## Acceptance Tests
- [ ] T1: Set 'hourly' digest -- generated hourly
- [ ] T2: Add 'deployment' keyword -- becomes Tier 1
- [ ] T3: Star a contact -- their messages become Tier 1
- [ ] T4: Remove keyword -- reverts to normal scoring" \
    "epic:10-notifications" "backend"

create_issue "US-10.7: Immediate Notification Delivery" "$MS11" "**Story:** As a user, I want Tier 1 notifications as push notifications.

**Story Points:** 5 | **Assigned To:** Backend-Msg 2 | **Deps:** US-10.1

## Acceptance Tests
- [ ] T1: @mention on different channel -- push with preview, click navigates
- [ ] T2: @mention on same channel -- no push (already visible)
- [ ] T3: Offline mobile -- push within 5s
- [ ] T4: Includes server, channel, author, message preview" \
    "epic:10-notifications" "backend"

create_issue "US-11.9: Digest UI" "$MS11" "**Story:** As a user, I want a digest view with categories and query.

**Story Points:** 5 | **Assigned To:** Frontend-Web | **Deps:** US-10.3

## Acceptance Tests
- [ ] T1: Digest badge on login
- [ ] T2: Structured list: decisions, blockers, pending, notable
- [ ] T3: Click item -- navigates to source
- [ ] T4: Query bar -- type 'deployment' for filtered results
- [ ] T5: 'Mark all caught up' -- clears unreads" \
    "epic:11-web-client" "frontend"

create_issue "US-10.4: Digest Query Interface" "$MS11" "**Story:** As a user, I want to ask questions about my digest.

**Story Points:** 5 | **Assigned To:** Frontend-Mobile | **Deps:** US-10.3

## Acceptance Tests
- [ ] T1: 'did anyone mention deployment?' -- filtered items
- [ ] T2: 'show me only blockers' -- blockers only
- [ ] T3: No matches -- 'No matching items'" \
    "epic:10-notifications" "ai/ml"

# =============================================================================
# SPRINT 12
# =============================================================================
echo "Sprint 12..."

create_issue "US-10.6: Mark as Caught Up" "$MS12" "**Story:** As a user, I want to mark digest as 'caught up' and clear unreads.

**Story Points:** 2 | **Assigned To:** Backend-AI 1 | **Deps:** US-10.3

## Acceptance Tests
- [ ] T1: Mark all caught up -- unread counts cleared for digested channels
- [ ] T2: New messages after -- new unreads appear normally
- [ ] T3: Mark without reading -- still clears" \
    "epic:10-notifications" "backend"

create_issue "Polish: Summarization edge cases" "$MS12" "**Story Points:** 3 | **Assigned To:** Backend-AI 1

Address edge cases: very short threads, media-heavy threads, code blocks, multilingual threads, rapid-fire conversations." \
    "epic:7-summarization" "polish"

create_issue "Polish: Search accuracy tuning" "$MS12" "**Story Points:** 5 | **Assigned To:** Backend-AI 2

Tune RRF weights, recency decay, authority weights, and embedding model selection based on beta feedback." \
    "epic:8-search" "polish"

create_issue "Polish: Moderation threshold tuning" "$MS12" "**Story Points:** 3 | **Assigned To:** Backend-AI 2

Tune Tier 1 auto-resolve confidence, Tier 2 flag threshold, and norm calibration based on false positive/negative rates." \
    "epic:9-moderation" "polish"

create_issue "Polish: Client UX bug fixes" "$MS12" "**Story Points:** 5 | **Assigned To:** Frontend-Web

Fix layout issues, state management edge cases, animation smoothness, and cross-browser compatibility." \
    "epic:11-web-client" "polish" "frontend"

create_issue "Polish: Mobile UX bug fixes" "$MS12" "**Story Points:** 5 | **Assigned To:** Frontend-Mobile

Fix touch targets, navigation transitions, offline edge cases, and platform-specific rendering." \
    "epic:12-desktop-mobile" "polish" "frontend"

create_issue "Polish: Performance optimization" "$MS12" "**Story Points:** 5 | **Assigned To:** Backend-Msg 1

Optimize DB queries, caching, WebSocket connection pooling, and event bus throughput." \
    "epic:13-observability" "polish" "backend"

create_issue "Polish: API error message cleanup" "$MS12" "**Story Points:** 3 | **Assigned To:** Backend-Msg 2

Standardize error responses: consistent codes, human-readable messages, proper HTTP status codes. Remove stack traces from production." \
    "epic:13-observability" "polish" "backend"

# =============================================================================
# SPRINT 13
# =============================================================================
echo "Sprint 13..."

create_issue "US-13.8: Launch Readiness Checklist" "$MS13" "**Story:** As the engineering team, I want a verified launch readiness checklist.

**Story Points:** 5 | **Assigned To:** All

## Acceptance Tests
- [ ] T1: Load test: 10K concurrent, 5K msg/s -- latency < 100ms (p95), zero data loss
- [ ] T2: Chaos: kill AI Pipeline -- messaging works, AI 'temporarily unavailable'
- [ ] T3: Chaos: kill 1/3 DB replicas -- failover < 30s
- [ ] T4: Incident response runbook exists
- [ ] T5: On-call rotation (2 engineers)
- [ ] T6: Rollback tested -- < 2 minutes
- [ ] T7: All SLOs have alerts
- [ ] T8: Security scan -- no critical/high vulns" \
    "epic:13-observability" "launch"

create_issue "Launch: Load Testing (10K concurrent, 5K msg/s)" "$MS13" "**Story Points:** 5 | **Assigned To:** Backend-Msg 1 + 2

Execute load tests at 10K concurrent users, 5K msg/s. Verify all SLOs under load. Document results." \
    "epic:13-observability" "launch" "backend"

create_issue "Launch: Chaos Testing" "$MS13" "**Story Points:** 5 | **Assigned To:** Backend-AI 1 + 2

Test: kill AI Pipeline, kill DB replicas, kill event bus, network partitions. Verify graceful degradation and recovery." \
    "epic:13-observability" "launch" "backend"

create_issue "Launch: Incident Response Runbook" "$MS13" "**Story Points:** 3 | **Assigned To:** Backend-Msg 1

Document procedures for each failure mode: messaging outage, AI failure, DB failover, event bus issues, security incidents. Include escalation paths." \
    "epic:13-observability" "launch"

create_issue "Launch: On-Call Rotation Setup" "$MS13" "**Story Points:** 2 | **Assigned To:** All

Establish on-call with primary/secondary. Configure PagerDuty with alert routing and escalation policies." \
    "epic:13-observability" "launch"

create_issue "Launch: Final Security Scan" "$MS13" "**Story Points:** 3 | **Assigned To:** Backend-AI 1

Dependency audit, infrastructure review, penetration testing, OWASP Top 10 verification. Remediate critical/high findings." \
    "epic:13-observability" "launch"

create_issue "Launch: Rollback Procedure Verification" "$MS13" "**Story Points:** 2 | **Assigned To:** Backend-Msg 2

Test rollback end-to-end. Verify < 2 minute restore. Document per-service rollback." \
    "epic:13-observability" "launch"

# --- Done! --------------------------------------------------------------------
echo ""
echo "=== Done! ==="
echo "Repository: https://github.com/$REPO"
echo "Milestones (sprints): 13"
echo "Labels (epics + metadata): 18"
echo "Issues (user stories + tasks): 101"
echo ""
echo "Next steps:"
echo "  1. Visit https://github.com/$REPO/milestones to see sprint planning"
echo "  2. Visit https://github.com/$REPO/issues to see all user stories"
echo "  3. Use GitHub Projects to create a board view for sprint management"
