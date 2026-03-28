# AIcord — Epics, User Stories, Acceptance Tests & Sprint Backlog

**Version:** 1.0
**Date:** 2026-03-28
**Source:** [Engineering Specification](./engineering-spec.md)
**Methodology:** Scrum — 2-week sprints
**Team:** 5-8 senior engineers (see [Team Structure](#team-structure))

---

## Table of Contents

1. [Team Structure](#team-structure)
2. [Sprint Calendar](#sprint-calendar)
3. [Epics Overview](#epics-overview)
4. [Epic 1 — Infrastructure & DevOps Foundation](#epic-1--infrastructure--devops-foundation)
5. [Epic 2 — Identity & Authentication](#epic-2--identity--authentication)
6. [Epic 3 — Server & Channel Management](#epic-3--server--channel-management)
7. [Epic 4 — Real-Time Messaging Engine](#epic-4--real-time-messaging-engine)
8. [Epic 5 — Permissions & Role System](#epic-5--permissions--role-system)
9. [Epic 6 — AI Inference Pipeline](#epic-6--ai-inference-pipeline)
10. [Epic 7 — Thread Summarization](#epic-7--thread-summarization)
11. [Epic 8 — Semantic Search](#epic-8--semantic-search)
12. [Epic 9 — AI Moderation (Tier 1 + 2)](#epic-9--ai-moderation-tier-1--2)
13. [Epic 10 — Notification & Digest Engine](#epic-10--notification--digest-engine)
14. [Epic 11 — Web Client](#epic-11--web-client)
15. [Epic 12 — Desktop & Mobile Clients](#epic-12--desktop--mobile-clients)
16. [Epic 13 — Observability, Security & Launch Readiness](#epic-13--observability-security--launch-readiness)
17. [Sprint Backlog](#sprint-backlog)
18. [Risk Register](#risk-register)

---

## Team Structure

**Team size:** 6 senior engineers (core), scalable to 8

| Role | Count | Focus Area |
|------|:-----:|------------|
| **Backend — Messaging** | 2 | Gateway, WebSocket, Messaging Service, Event Bus, Presence |
| **Backend — AI/ML** | 2 | AI Pipeline, Summarization, Search, Moderation, Embeddings |
| **Frontend — Web/Desktop** | 1 | Web SPA, Electron wrapper, real-time state management |
| **Frontend — Mobile** | 1 | React Native (iOS + Android) |
| **Flex (scale to 8)** | 0-2 | Infrastructure/DevOps, or additional frontend/backend as bottlenecks emerge |

**Shared responsibilities (all engineers):**
- Code review (2 approvals required for merge)
- On-call rotation (post-M4)
- Writing and maintaining tests for owned services

**Assumptions:**
- Product manager and designer are external to this team but available for sprint planning and reviews.
- A dedicated DevOps/SRE hire joins by Sprint 3 (counted as one of the 2 flex slots).

---

## Sprint Calendar

Phase 1 = 6 months = **13 two-week sprints** (accounting for holidays/buffer).

| Sprint | Dates | Milestone Alignment |
|--------|-------|-------------------|
| S1 | Weeks 1-2 | Infrastructure bootstrap |
| S2 | Weeks 3-4 | M1: Core Messaging (start) |
| S3 | Weeks 5-6 | M1: Core Messaging |
| S4 | Weeks 7-8 | M1: Core Messaging (complete) |
| S5 | Weeks 9-10 | M2: AI Foundation (start) |
| S6 | Weeks 11-12 | M2: AI Foundation (complete) |
| S7 | Weeks 13-14 | M3: Summarization + Search (start) |
| S8 | Weeks 15-16 | M3: Summarization + Search (complete) |
| S9 | Weeks 17-18 | M4: Moderation (start) |
| S10 | Weeks 19-20 | M4: Moderation (complete) |
| S11 | Weeks 21-22 | M5: Digest + Polish (start) |
| S12 | Weeks 23-24 | M5: Digest + Polish (complete) |
| S13 | Weeks 25-26 | M6: Launch |

---

## Epics Overview

| # | Epic | Stories | Sprints | Milestone |
|---|------|:-------:|:-------:|-----------|
| 1 | Infrastructure & DevOps Foundation | 6 | S1 | — |
| 2 | Identity & Authentication | 7 | S1-S2 | M1 |
| 3 | Server & Channel Management | 8 | S2-S3 | M1 |
| 4 | Real-Time Messaging Engine | 10 | S2-S4 | M1 |
| 5 | Permissions & Role System | 6 | S3-S4 | M1 |
| 6 | AI Inference Pipeline | 8 | S5-S6 | M2 |
| 7 | Thread Summarization | 7 | S7-S8 | M3 |
| 8 | Semantic Search | 8 | S7-S8 | M3 |
| 9 | AI Moderation (Tier 1 + 2) | 9 | S9-S10 | M4 |
| 10 | Notification & Digest Engine | 7 | S11-S12 | M5 |
| 11 | Web Client | 12 | S2-S12 | M1-M5 |
| 12 | Desktop & Mobile Clients | 5 | S4-S12 | M1-M5 |
| 13 | Observability, Security & Launch Readiness | 8 | S1, S10-S13 | M6 |
| | **Total** | **101** | | |

---

## Epic 1 — Infrastructure & DevOps Foundation

**Goal:** Establish the container orchestration platform, CI/CD pipelines, data stores, and development environments so all subsequent work has a stable foundation.

**Owner:** Backend — Messaging (+ Flex/DevOps if available)

---

### US-1.1: Container Orchestration Setup

**As a** developer,
**I want** a container orchestration cluster provisioned in at least two regions,
**so that** all services can be deployed, scaled, and managed from day one.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Deploy a hello-world container to both regions | Container runs and responds to health checks in < 60s per region |
| T2 | Scale container from 1 to 3 replicas | All 3 replicas become healthy within 2 minutes |
| T3 | Kill a replica | Orchestrator replaces it automatically within 30s |
| T4 | Run `kubectl get nodes` (or equivalent) | Shows nodes in 2 distinct availability zones |

---

### US-1.2: CI/CD Pipeline

**As a** developer,
**I want** an automated CI/CD pipeline that builds, tests, and deploys every merged PR,
**so that** code reaches staging within minutes and production within one manual approval.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Push a commit to `main` | CI triggers within 30s, runs lint + unit tests + build |
| T2 | CI passes | Artifact is pushed to container registry and deployed to staging automatically |
| T3 | CI fails (introduce a failing test) | Deploy is blocked; PR author is notified |
| T4 | Approve production deploy | Artifact rolls out to production with zero-downtime (rolling update) |
| T5 | Rollback production | Previous version is restored within 2 minutes |

---

### US-1.3: Data Store Provisioning

**As a** developer,
**I want** the primary relational DB, document store, vector store, cache layer, and object storage provisioned and accessible from all services,
**so that** data persistence is available before service development begins.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Write and read a row to the relational DB from a test service | Round-trip completes in < 10ms |
| T2 | Write and read a document to the document store | Round-trip completes in < 15ms |
| T3 | Insert and query a vector in the vector store | ANN query returns the inserted vector as top result |
| T4 | Set and get a key in the cache layer | Round-trip completes in < 5ms |
| T5 | Upload and download a 1MB file to object storage | Round-trip completes in < 2s |
| T6 | Verify encryption at rest is enabled for all stores | Encryption status check returns true for all stores |

---

### US-1.4: Event Bus Setup

**As a** developer,
**I want** a message broker deployed and configured for pub/sub event delivery,
**so that** services can communicate asynchronously from Sprint 2 onward.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Publish a test event to a topic | Event is received by a subscribed consumer within 100ms |
| T2 | Publish 10,000 events/second | Consumer processes all events with < 1% loss |
| T3 | Consumer goes offline, comes back | Missed events are replayed from offset |
| T4 | Create and destroy topics programmatically | Topics are created/destroyed without manual intervention |

---

### US-1.5: Development Environment Parity

**As a** developer,
**I want** a local development environment that mirrors staging (containerized services, same DB schemas, same event bus),
**so that** I can develop and test locally with confidence.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Run `make dev-up` (or equivalent) | All services start locally within 3 minutes |
| T2 | Send a test message through the local Gateway | Message is persisted and an event is published |
| T3 | Local environment uses same DB migrations as staging | Schema diff between local and staging returns zero differences |

---

### US-1.6: Service Template & Boilerplate

**As a** developer,
**I want** a standardized service template with health checks, structured logging, configuration management, and event bus integration,
**so that** new services can be scaffolded in < 30 minutes.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Scaffold a new service from the template | Service compiles, starts, and responds to `/health` |
| T2 | Service emits a structured JSON log on startup | Log includes service name, version, timestamp, and log level |
| T3 | Service reads config from environment variables | Changing an env var changes the service's behavior without recompile |
| T4 | Service publishes an event on the event bus | Event is received by a test consumer |

---

## Epic 2 — Identity & Authentication

**Goal:** Users can register, log in, manage sessions, and authenticate via OAuth. JWT tokens are issued and validated at the Gateway.

**Owner:** Backend — Messaging

---

### US-2.1: Email + Password Registration

**As a** new user,
**I want** to register with my email and a password,
**so that** I can create an account and access the platform.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Register with valid email and password (8+ chars, mixed case + number) | Account created, verification email sent, 201 response |
| T2 | Register with already-used email | 409 Conflict with clear error message |
| T3 | Register with weak password ("1234") | 400 Bad Request with password requirements |
| T4 | Verify email with link from verification email | Account status changes to `verified` |
| T5 | Attempt login before verification | 403 with "please verify your email" message |
| T6 | Verify password is stored as bcrypt hash (cost 12+) | Raw password is not present in any DB column |

---

### US-2.2: Email + Password Login

**As a** registered user,
**I want** to log in with my email and password,
**so that** I receive an access token and can use the platform.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Login with correct credentials | 200 response with JWT access token (15-min TTL) and refresh token (30-day TTL) |
| T2 | Login with wrong password | 401 Unauthorized, no token issued |
| T3 | Login with non-existent email | 401 Unauthorized (same response as wrong password — no user enumeration) |
| T4 | Decode JWT | Contains `user_id`, `exp`, `iat`, no sensitive data (no email, no password hash) |

---

### US-2.3: Token Refresh & Session Management

**As a** logged-in user,
**I want** my session to persist seamlessly via token refresh,
**so that** I don't have to log in every 15 minutes.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Call `/auth/refresh` with valid refresh token | New access token issued, refresh token rotated |
| T2 | Reuse an already-rotated refresh token | All sessions for that user are invalidated (token theft detection) |
| T3 | Refresh token after 30 days | 401 — refresh token expired, user must re-login |
| T4 | Logout | Refresh token is revoked, subsequent refresh fails |

---

### US-2.4: OAuth Login (Google, GitHub)

**As a** user,
**I want** to register/login via Google or GitHub,
**so that** I can use the platform without creating a separate password.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Click "Login with Google" → complete OAuth flow | Account created (if new) or logged in (if existing), tokens issued |
| T2 | Click "Login with GitHub" → complete OAuth flow | Same as T1 |
| T3 | OAuth with email that matches existing password account | Accounts are linked; user can log in with either method |
| T4 | OAuth provider returns error | User sees a clear error message, not a stack trace |

---

### US-2.5: TOTP Two-Factor Authentication

**As a** security-conscious user,
**I want** to enable TOTP-based 2FA on my account,
**so that** my account is protected even if my password is compromised.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Enable 2FA → receive QR code + secret | User scans QR in authenticator app, confirms with a valid code |
| T2 | Login with 2FA enabled → enter correct TOTP code | Login succeeds |
| T3 | Login with 2FA enabled → enter wrong TOTP code | 401 — "Invalid 2FA code" |
| T4 | Disable 2FA with valid TOTP code + password confirmation | 2FA disabled, login works without code |
| T5 | Server owner attempts to disable 2FA | Blocked — server owners must have 2FA enabled |

---

### US-2.6: Gateway Authentication Middleware

**As the** API Gateway,
**I want** to validate JWT tokens on every request and reject unauthenticated calls,
**so that** no unauthenticated request reaches any backend service.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Request with valid Bearer token | Request is forwarded to backend service with `X-User-Id` header |
| T2 | Request with expired token | 401 Unauthorized |
| T3 | Request with malformed token | 401 Unauthorized |
| T4 | Request with no Authorization header | 401 Unauthorized |
| T5 | Request to public endpoints (`/auth/register`, `/auth/login`) | Passes without token |

---

### US-2.7: User Profile CRUD

**As a** user,
**I want** to view and edit my display name, avatar, and status,
**so that** other users can identify me across servers.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | GET `/users/@me` | Returns current user profile |
| T2 | PATCH `/users/@me` with new display name | Display name updated, 200 response |
| T3 | Upload avatar image (< 5MB, PNG/JPG) | Avatar URL updated, image served via CDN |
| T4 | Upload avatar > 5MB | 413 Payload Too Large |
| T5 | Set custom status text (max 128 chars) | Status visible to other users in shared servers |

---

## Epic 3 — Server & Channel Management

**Goal:** Users can create and join servers, create and organize channels and categories, and manage server settings.

**Owner:** Backend — Messaging

---

### US-3.1: Create Server

**As a** user,
**I want** to create a new server with a name and optional icon,
**so that** I can start a community.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | POST `/servers` with name "My Community" | Server created, creator is owner, default #general channel auto-created |
| T2 | Server name < 2 characters | 400 Bad Request |
| T3 | Server name > 100 characters | 400 Bad Request |
| T4 | Server has default `ai_config` with all AI features enabled | Verified via GET `/servers/{id}` |

---

### US-3.2: Join & Leave Server

**As a** user,
**I want** to join a server via invite link and leave servers I've joined,
**so that** I can participate in communities.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Generate invite link for a server | Returns a unique invite code/URL |
| T2 | Use invite link to join | User is added as member, `member.joined` event published |
| T3 | Use expired invite link | 410 Gone |
| T4 | Leave server | User removed from members, `member.left` event published |
| T5 | Owner tries to leave without transferring ownership | 400 — must transfer ownership first |

---

### US-3.3: Channel CRUD

**As a** server admin,
**I want** to create, edit, reorder, and delete text channels,
**so that** I can organize the server's communication structure.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Create text channel with name "backend-dev" | Channel created, visible to members with `VIEW_CHANNEL` |
| T2 | Edit channel name and topic | Updated, `CHANNEL_UPDATE` event pushed to subscribers |
| T3 | Reorder channels (set position) | New order reflected in GET `/servers/{id}/channels` |
| T4 | Delete channel | Channel and all messages soft-deleted, no longer visible |
| T5 | Non-admin creates channel | 403 Forbidden |

---

### US-3.4: Channel Categories

**As a** server admin,
**I want** to group channels under named categories,
**so that** the server sidebar is organized.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Create category "Development" | Category appears in server channel list |
| T2 | Move channel into category | Channel's `category_id` updated, client reflects the grouping |
| T3 | Collapse category in client | Channels under it are hidden (client-side state) |
| T4 | Delete category | Channels under it become uncategorized, not deleted |

---

### US-3.5: Thread Creation & Management

**As a** user,
**I want** to start a thread from any message,
**so that** I can have a focused conversation without cluttering the main channel.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Create thread from a message | Thread created with `starter_message_id` set, `thread.created` event published |
| T2 | Post message in thread | Message stored with `thread_id`, visible only in thread view |
| T3 | Thread `message_count` updates | Denormalized count matches actual message count |
| T4 | Archive thread | `is_archived: true`, no new messages allowed |
| T5 | Lock thread | `is_locked: true`, only admins can post |
| T6 | `last_activity` timestamp updates on new message | Timestamp matches the latest message's `created_at` |

---

### US-3.6: Message Reactions

**As a** user,
**I want** to add emoji reactions to messages,
**so that** I can respond without sending a full message.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Add reaction to message | Reaction appears, `MESSAGE_REACTION_ADD` event pushed |
| T2 | Remove own reaction | Reaction removed, `MESSAGE_REACTION_REMOVE` event pushed |
| T3 | Multiple users react with same emoji | Reaction count increments, list shows all reactors |
| T4 | User without `ADD_REACTIONS` permission | 403 Forbidden |

---

### US-3.7: Server Settings & AI Config

**As a** server owner,
**I want** to configure server-level AI settings (toggle summarization, moderation, search, digest),
**so that** I control which AI features are active.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Disable summarization server-wide | Thread summaries are no longer generated for any channel |
| T2 | Disable moderation server-wide | Messages are not scanned by the moderation pipeline |
| T3 | Re-enable a feature | Feature resumes processing new content (does not backfill) |
| T4 | Non-owner attempts to change AI config | 403 Forbidden |

---

### US-3.8: Per-Channel AI Config Override

**As a** server admin,
**I want** to override AI settings per channel (e.g., disable summaries in #memes but keep them in #engineering),
**so that** AI behavior is appropriate per context.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Disable summarization for #memes channel | Summaries are not generated in #memes but work in other channels |
| T2 | Channel override takes precedence over server setting | If server=on and channel=off, feature is off for that channel |
| T3 | Remove channel override | Channel falls back to server-level setting |

---

## Epic 4 — Real-Time Messaging Engine

**Goal:** Users can send, receive, edit, and delete messages in real time over WebSocket, with presence and typing indicators.

**Owner:** Backend — Messaging

---

### US-4.1: WebSocket Connection Lifecycle

**As a** client,
**I want** to establish, maintain, and recover a WebSocket connection to the Gateway,
**so that** I receive real-time events.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Open WSS connection with valid token | Receive `READY` event with user, servers, unread counts, session_id |
| T2 | Open WSS with invalid token | Connection rejected with 4001 close code |
| T3 | Send `HEARTBEAT` every 30s | Connection stays alive, server acknowledges each heartbeat |
| T4 | Miss 2 heartbeats | Server closes connection, client triggers reconnect |
| T5 | Reconnect after drop | Client receives missed events from last `seq` number, state is consistent |
| T6 | Open connections from 2 clients (web + mobile) | Both receive events independently |

---

### US-4.2: Send Message

**As a** user,
**I want** to send a text message to a channel,
**so that** other members can see it in real time.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Send "Hello world" to #general | Message persisted, `MESSAGE_CREATE` event pushed to all subscribers |
| T2 | Message appears within 100ms (p95) | Measured at recipient's client |
| T3 | Message has snowflake-style ID (time-sortable) | IDs extracted from two sequential messages sort correctly |
| T4 | Message > 4,000 characters | 400 Bad Request |
| T5 | User without `SEND_MESSAGES` permission | 403 Forbidden |
| T6 | Message includes @mention | `mentions` array contains the mentioned user's ID |

---

### US-4.3: Edit Message

**As a** message author,
**I want** to edit my own message,
**so that** I can fix mistakes.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | PATCH `/messages/{id}` with new content | Content updated, `is_edited: true`, `edited_at` set, `MESSAGE_UPDATE` event pushed |
| T2 | Non-author attempts edit | 403 Forbidden |
| T3 | Admin edits any message (with `MANAGE_MESSAGES`) | Edit succeeds |

---

### US-4.4: Delete Message

**As a** message author or moderator,
**I want** to delete a message,
**so that** inappropriate or incorrect content is removed.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Author deletes own message | `is_deleted: true`, `MESSAGE_DELETE` event pushed, content no longer visible |
| T2 | Admin deletes any message (with `MANAGE_MESSAGES`) | Delete succeeds |
| T3 | Non-author without permissions deletes message | 403 Forbidden |
| T4 | `message.deleted` event published to Event Bus | Downstream consumers (search index, summarization) are notified |

---

### US-4.5: Message Replies

**As a** user,
**I want** to reply to a specific message,
**so that** the context of my response is clear.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Send message with `reply_to` set to another message's ID | Reply stored with reference, client renders as a reply with preview of parent |
| T2 | Reply to a message in a different channel | 400 Bad Request — replies must be in the same channel |
| T3 | Parent message is deleted | Reply remains visible but parent preview shows "Original message deleted" |

---

### US-4.6: File Attachments

**As a** user,
**I want** to attach files (images, documents) to messages,
**so that** I can share content inline.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Upload a 2MB PNG image with a message | File stored in object storage, URL in `attachments[]`, image renders inline |
| T2 | Upload a 25MB file | Succeeds (max size) |
| T3 | Upload a 26MB file | 413 Payload Too Large |
| T4 | Upload an executable (.exe) | Blocked by type validation |
| T5 | File is virus-scanned before serving | Infected file is quarantined, user notified |

---

### US-4.7: Typing Indicators

**As a** user,
**I want** to see when other users are typing in a channel,
**so that** I know a response is coming.

**Story Points:** 2

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | User A starts typing in #general | User B (subscribed) receives `TYPING_START` event with `user_id` |
| T2 | User A stops typing (no event for 8s) | Typing indicator disappears on User B's client |
| T3 | 5 users typing simultaneously | All 5 shown in typing indicator |

---

### US-4.8: Presence System

**As a** user,
**I want** to see who is online, idle, or offline in the server member list,
**so that** I know who is available.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | User logs in | Status changes to `online`, `PRESENCE_UPDATE` pushed to server members |
| T2 | User idle for 5 minutes (no client focus) | Status changes to `idle` |
| T3 | User closes client / heartbeat timeout | Status changes to `offline` within 60s |
| T4 | Server with > 10,000 members | Presence sent only for friends and visible sidebar members |
| T5 | Presence propagation latency | < 500ms from status change to recipient notification |

---

### US-4.9: Unread Tracking

**As a** user,
**I want** channels and threads to show unread message counts and highlight unread content,
**so that** I can see what's new.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | User opens channel, reads all messages | `lastReadId` updated, unread count = 0 |
| T2 | New message arrives in channel user hasn't viewed | Unread count increments, channel is visually highlighted |
| T3 | User scrolls to bottom of channel | Unread count clears |
| T4 | `READY` event includes accurate unread counts per channel | Counts match actual unread messages |

---

### US-4.10: Message Ordering & Deduplication

**As a** user,
**I want** messages to always appear in the correct order, even under network jitter,
**so that** conversations make sense.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Two users send messages milliseconds apart | Messages appear in consistent causal order on all clients |
| T2 | Client receives duplicate `MESSAGE_CREATE` (at-least-once) | Client deduplicates by message ID, message appears once |
| T3 | Client reconnects and replays events | No duplicate messages in the rendered view |
| T4 | Scroll up to load history, scroll back down | Messages merge seamlessly with live feed, no gaps or duplicates |

---

## Epic 5 — Permissions & Role System

**Goal:** Server admins can create roles, assign permissions, and apply per-channel overrides. The permission model is evaluated for every action.

**Owner:** Backend — Messaging

---

### US-5.1: Role CRUD

**As a** server admin,
**I want** to create, edit, and delete custom roles,
**so that** I can define permission groups for my community.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Create role "Moderator" with `MANAGE_MESSAGES`, `VIEW_MODERATION` | Role created, assignable to members |
| T2 | Edit role (add `BAN_MEMBERS`) | Permission updated |
| T3 | Delete role | Members who had only this role revert to @everyone defaults |
| T4 | Roles have `position` for hierarchy | Higher-position roles override lower ones |
| T5 | Non-admin creates role | 403 Forbidden |

---

### US-5.2: Assign/Remove Roles

**As a** server admin,
**I want** to assign and remove roles to/from members,
**so that** I can control their permissions.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Assign "Moderator" role to user | User immediately gains associated permissions |
| T2 | Remove "Moderator" role | Permissions revoked immediately |
| T3 | Admin assigns role higher than their own position | 403 Forbidden — can't assign roles above your own |

---

### US-5.3: Channel Permission Overrides

**As a** server admin,
**I want** to override role permissions per channel (e.g., deny `SEND_MESSAGES` for @everyone in #announcements),
**so that** specific channels have custom access rules.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Deny `SEND_MESSAGES` for @everyone in #announcements | Regular members cannot post in #announcements |
| T2 | Allow `SEND_MESSAGES` for "Moderator" role in #announcements | Moderators can still post |
| T3 | Effective permission = server role + channel override | Computed correctly per the layered model |
| T4 | Remove channel override | Channel reverts to server-level role permissions |

---

### US-5.4: Permission Evaluation at Runtime

**As the** Messaging Service,
**I want** to evaluate permissions before every action (send, edit, delete, react, manage),
**so that** unauthorized actions are blocked.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | User sends message — has `SEND_MESSAGES` | Message sent successfully |
| T2 | User sends message — lacks `SEND_MESSAGES` | 403 Forbidden |
| T3 | User with `ADMINISTRATOR` permission | Bypasses all permission checks (except ownership-only actions) |
| T4 | Permission check latency | < 5ms per evaluation (cached) |
| T5 | Permission cache invalidated on role/override change | Next action reflects the new permissions |

---

### US-5.5: AI-Specific Permission Flags

**As a** server admin,
**I want** granular control over AI features per channel and per user,
**so that** AI behavior matches the channel's purpose.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Set `AI_SUMMARIES_ENABLED: false` for #random | No summaries generated in #random |
| T2 | User sets `AI_KNOWLEDGE_BASE_OPT_OUT: true` | User's messages are excluded from KB extraction |
| T3 | User sets `AI_DIGEST_ENABLED: false` | User receives no digests |
| T4 | AI permission flags default correctly | All ON for channels; opt-out OFF for users |

---

### US-5.6: Permission-Aware API Responses

**As a** user,
**I want** the API to return only channels and content I have access to,
**so that** I never see channels I shouldn't.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | GET server channels — user lacks `VIEW_CHANNEL` on #leadership | #leadership is not in the response |
| T2 | Search results from #leadership | Not included in results for unauthorized user |
| T3 | Direct message API call to a hidden channel | 404 Not Found (not 403 — avoid confirming existence) |

---

## Epic 6 — AI Inference Pipeline

**Goal:** Deploy the central AI orchestration layer that all AI features route through, including model routing, embedding generation, cost controls, and tiered latency management.

**Owner:** Backend — AI/ML

---

### US-6.1: AI Pipeline Service Scaffold

**As a** developer,
**I want** the AI Pipeline service deployed with health checks, logging, and event bus integration,
**so that** it can receive inference requests from other services.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Service starts and responds to `/health` | 200 OK with version and status |
| T2 | Service subscribes to `message.created` events | Events received and logged |
| T3 | Service exposes an internal gRPC/REST inference endpoint | Test request returns a response (mock model) |

---

### US-6.2: Model Registry & Request Router

**As the** AI Pipeline,
**I want** a model registry that maps inference requests to the appropriate model based on tier and task type,
**so that** real-time tasks use fast models and background tasks use capable models.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Submit real-time tier request | Routed to smallest/fastest registered model |
| T2 | Submit background tier request | Routed to largest/most capable registered model |
| T3 | Register a new model in the registry | Model appears in routing options without redeployment |
| T4 | Model becomes unhealthy | Requests reroute to fallback model automatically |
| T5 | Request with unrecognized task type | Returns error, does not crash |

---

### US-6.3: Embedding Generation Worker

**As the** AI Pipeline,
**I want** to generate vector embeddings for every message asynchronously,
**so that** semantic search, summarization, and moderation have embeddings available.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | `message.created` event fires | Embedding generated and stored in vector store within 10s |
| T2 | Embedding is linked to message by `message_id` | Vector store query by `message_id` returns the embedding |
| T3 | Burst of 1,000 messages in 10 seconds | All embeddings generated within 60s (batch optimization kicks in) |
| T4 | Embedding model returns error | Message is queued for retry, no embedding gap in normal flow |
| T5 | Embedding dimensions match configured model | All vectors have consistent dimensionality |

---

### US-6.4: Inference Cache

**As the** AI Pipeline,
**I want** a cache layer that deduplicates identical or semantically similar inference requests,
**so that** we avoid redundant model calls and reduce cost.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Submit identical query twice | Second request served from cache, no model invocation |
| T2 | Submit semantically similar query (cosine > 0.95) | Cache hit, cached result returned |
| T3 | Submit distinct query | Cache miss, model invoked, result cached |
| T4 | Cache entry expires after TTL | Subsequent request invokes model again |
| T5 | Cache hit rate is tracked as a metric | Metric visible in monitoring dashboard |

---

### US-6.5: Tiered Latency Enforcement

**As the** AI Pipeline,
**I want** to enforce maximum latency per tier (real-time < 500ms, near-RT < 5s, background < 5min),
**so that** slow inference never blocks the user experience.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Real-time request exceeds 500ms | Request cancelled, silent fallback (no result returned, no error shown to user) |
| T2 | Near-real-time request exceeds 5s | Timeout response returned with "temporarily unavailable" indicator |
| T3 | Background request exceeds 5min | Retry with backoff, skip after 3 failures, logged as warning |
| T4 | Latency percentiles per tier visible in metrics | p50, p95, p99 tracked and alerted on |

---

### US-6.6: Per-Server Cost Governor

**As the** AI Pipeline,
**I want** to enforce a daily inference token budget per server,
**so that** no single server consumes disproportionate AI resources.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Server with budget 100K tokens uses 100K tokens | Background tasks deferred, near-RT features switch to smaller models |
| T2 | Server with budget 100K tokens uses 50K tokens | All features operate normally |
| T3 | Budget resets at midnight UTC | Server's token counter returns to 0 |
| T4 | Token usage per server visible in admin dashboard | Real-time counter with breakdown by feature type |

---

### US-6.7: Token Usage Tracking & Metrics

**As a** platform operator,
**I want** every inference request logged with input tokens, output tokens, model used, latency, and tier,
**so that** I can monitor cost, performance, and usage patterns.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Inference request completes | Log entry created with all required fields |
| T2 | Query token usage for server X in last 24 hours | Returns breakdown by feature (summarization, search, moderation, embedding) |
| T3 | Cost alert triggers when daily spend exceeds budget by 20% | Alert sent to platform ops channel |

---

### US-6.8: Graceful Degradation

**As a** user,
**I want** the platform to work normally even when AI services are down,
**so that** I can still chat without interruption.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | AI Pipeline is completely down | Messages send and receive normally, no errors |
| T2 | AI Pipeline is down | Summarization, search, and digest features show "temporarily unavailable" |
| T3 | AI Pipeline recovers | Features resume automatically, background tasks process queued work |
| T4 | AI degradation status is visible in client | Subtle indicator (e.g., grayed-out AI icon) — not an intrusive error banner |

---

## Epic 7 — Thread Summarization

**Goal:** Threads are automatically summarized when they reach length/inactivity thresholds. Users can also request summaries on demand. Summaries are structured and pinned to thread headers.

**Owner:** Backend — AI/ML

---

### US-7.1: Auto-Summary Trigger on Message Count

**As a** user reading a thread,
**I want** the thread to be automatically summarized when it exceeds 20 messages,
**so that** I can quickly understand the discussion without reading everything.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Thread reaches 20 messages | `ThreadSummary` generated and attached to thread within 15s |
| T2 | Thread has 19 messages | No summary generated |
| T3 | Summary contains `question`, `key_points`, and `conclusion` fields | Structured content is present (null allowed for fields where not applicable) |
| T4 | Server has summarization disabled | No summary generated even at 20+ messages |

---

### US-7.2: Auto-Summary Trigger on Inactivity

**As a** user,
**I want** a thread to be summarized when conversation ends (10 minutes of inactivity),
**so that** completed discussions have a record.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Thread with 25 messages, no new message for 10 minutes | Summary generated |
| T2 | Thread with 5 messages, no new message for 10 minutes | No summary (below minimum threshold) |
| T3 | New message arrives at 9 minutes | Inactivity timer resets |

---

### US-7.3: On-Demand Summary

**As a** user,
**I want** to request a thread summary by @mentioning the AI or clicking a button,
**so that** I can get a summary of any thread at any time.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | User types `@AI summarize` in a thread | Summary generated within 10s and posted/pinned |
| T2 | POST `/threads/{id}/summary/request` | Summary generated and returned via API |
| T3 | Request summary of a 3-message thread | Summary generated (on-demand has no minimum threshold) |
| T4 | Request summary in channel with AI disabled | 403 — AI features disabled for this channel |

---

### US-7.4: Summary Structure & Metadata

**As a** user viewing a summary,
**I want** the summary to show the question discussed, key points, conclusion, and action items with AI metadata,
**so that** I trust and can verify the summary.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Summary for a Q&A thread | `question` field populated, `conclusion` contains the answer |
| T2 | Summary for a debate with action items | `action_items[]` populated with task and assignee |
| T3 | Summary includes AI metadata | `model_used`, `confidence`, `source_message_range` present |
| T4 | Summary is visually marked as AI-generated in client | AI badge/label rendered alongside summary content |

---

### US-7.5: Re-Summarization on Thread Update

**As a** user,
**I want** the summary to update when significant new messages are added to a previously summarized thread,
**so that** the summary stays accurate.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | 3 new messages with no decision change | Summary version unchanged |
| T2 | New message reverses the thread's conclusion | Summary regenerated, `version` incremented |
| T3 | Previous summary version retained | GET `/threads/{id}/summary?version=1` returns original |
| T4 | `THREAD_SUMMARY_UPDATE` event pushed | Subscribed clients receive the updated summary |

---

### US-7.6: User Feedback on Summaries

**As a** thread participant,
**I want** to flag a summary as inaccurate or edit it,
**so that** misleading summaries are corrected.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | User clicks "Flag as inaccurate" | Flag recorded in `summary.feedback.flags[]` |
| T2 | User edits the summary conclusion | Edit recorded in `summary.feedback.edits[]`, summary displays edited version |
| T3 | Summary flagged 3+ times | Queued for re-generation with flag context |

---

### US-7.7: Topic Segmentation for Long Threads

**As a** user reading a 50+ message thread,
**I want** the thread split into collapsible topic segments,
**so that** I can jump to the section I care about.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Thread with 60 messages spanning 3 topics | 3 segments returned, each with a one-line header |
| T2 | Client renders segments as collapsible sections | Expanding shows messages, collapsing hides them |
| T3 | Thread with 40 messages | No segmentation (below 50-message threshold) |
| T4 | Segment anchors allow direct linking | URL with segment anchor scrolls to correct position |

---

## Epic 8 — Semantic Search

**Goal:** Users can search server history with natural-language queries and receive synthesized answers with source citations, not raw message lists.

**Owner:** Backend — AI/ML

---

### US-8.1: Search Index Setup

**As the** Search Service,
**I want** a dual-index (vector + keyword) per server, populated from the message stream,
**so that** search queries have data to work with.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | `message.created` event fires | Message indexed in both vector and keyword indices within 30s |
| T2 | `message.deleted` event fires | Message removed from both indices within 30s |
| T3 | `message.updated` event fires | Old content replaced with new in both indices |
| T4 | Query vector index with an embedding | Returns semantically similar messages |
| T5 | Query keyword index with exact phrase | Returns messages containing that exact phrase |

---

### US-8.2: Natural-Language Query Understanding

**As a** user,
**I want** to type a question like "what did the team decide about caching?" and have it understood,
**so that** I don't have to guess the right keywords.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Query: "what was decided about the API migration?" | Intent classified as `factual`, entities extracted: topic="API migration" |
| T2 | Query: "show me discussions about performance last week" | Intent classified as `temporal`, date range extracted, topic="performance" |
| T3 | Query: "find messages where someone asked for help with GraphQL" | Intent classified as `intent-based`, target intent="help request", topic="GraphQL" |
| T4 | Query: "what's been discussed about the redesign?" | Intent classified as `exploratory` |

---

### US-8.3: Hybrid Retrieval (Vector + Keyword)

**As the** Search Service,
**I want** to combine vector similarity and keyword matching for retrieval,
**so that** results capture both semantic meaning and exact terms.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Query about "caching strategy" | Results include messages using "caching", "cache", "memoization", and "Redis" (semantic matches) |
| T2 | Query for exact identifier "PRJ-1234" | Keyword index returns exact matches even if embeddings don't capture identifiers well |
| T3 | Results are ranked by RRF fusion | Scores from both indices are combined, top results reflect both signals |

---

### US-8.4: Permission-Aware Search Filtering

**As a** user,
**I want** search results to only include messages from channels I have access to,
**so that** private conversations stay private.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | User searches — has access to 10 of 20 channels | Results only from the 10 accessible channels |
| T2 | Admin searches — has access to all channels | Results from all channels |
| T3 | User gains access to a new channel | Next search includes results from the new channel |
| T4 | Synthesized answer never cites a message from an inaccessible channel | Verified by inspecting citation source_ids |

---

### US-8.5: Answer Synthesis

**As a** user,
**I want** the search to return a direct, synthesized answer to my question (not just a list of messages),
**so that** I get the information I need quickly.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Factual query: "what's the API rate limit?" | Synthesized answer: "The API rate limit is 250 req/min [source: #backend, March 15]" |
| T2 | Exploratory query: "what's been discussed about the redesign?" | Thematic summary with 3-5 bullet points, each linked to a source thread |
| T3 | No relevant results | Response: "No results found for this query" (not a hallucinated answer) |
| T4 | Answer includes inline source citations | Each factual claim links to the originating message |
| T5 | "Show raw results" toggle | Switches from synthesized view to paginated raw message list |

---

### US-8.6: Authority-Weighted Ranking

**As a** user,
**I want** search results weighted by source authority (pinned > admin > regular),
**so that** authoritative answers rank higher than casual comments.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | A pinned message and a casual message both match | Pinned message ranks higher |
| T2 | An admin's message and a new member's message both match | Admin's message ranks higher |
| T3 | Authority weights are configurable per server | Weight adjustments reflected in ranking |

---

### US-8.7: Recency Decay

**As a** user,
**I want** more recent results to rank slightly higher than old ones (unless the old one is authoritative),
**so that** I get current information.

**Story Points:** 2

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Two equally relevant messages, one from today and one from 6 months ago | Today's message ranks higher |
| T2 | A pinned message from 6 months ago vs. a casual message from today | Pinned message still ranks higher (authority beats recency) |
| T3 | Recency half-life configurable (default 30 days) | Changing half-life changes ranking behavior |

---

### US-8.8: Search Performance

**As a** user,
**I want** search results to return within 5 seconds,
**so that** search feels responsive.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Search in server with 1M messages | First results in < 2s, synthesized answer in < 5s (p95) |
| T2 | Search in server with 100 messages | Results in < 1s |
| T3 | 100 concurrent search queries | All complete within 5s (p95), no query starvation |

---

## Epic 9 — AI Moderation (Tier 1 + 2)

**Goal:** Messages are automatically scanned for content violations. Clear violations are auto-resolved (Tier 1). Ambiguous cases are flagged for human review (Tier 2). A moderator dashboard provides efficient review tools.

**Owner:** Backend — AI/ML (pipeline) + Frontend (dashboard)

---

### US-9.1: Moderation Pipeline Integration

**As the** Moderation Service,
**I want** to receive every `message.created` event and evaluate it for violations,
**so that** content is screened before or shortly after delivery.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Message sent in moderation-enabled channel | Moderation worker processes it within 2s |
| T2 | Message sent in moderation-disabled channel | Message is not processed by moderation |
| T3 | Moderation worker crashes | Message is retried via event bus redelivery |

---

### US-9.2: Tier 1 — Auto-Resolve

**As a** community member,
**I want** clear-cut violations (slurs, spam, phishing links) to be removed automatically,
**so that** the channel stays clean without waiting for a human moderator.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Message contains a known slur | Removed within 500ms, audit log entry created, author notified |
| T2 | Message is obvious spam (repeated link, all-caps, new account) | Removed, classified as spam |
| T3 | Message contains a phishing link | Removed, classified as phishing |
| T4 | Auto-resolve confidence > 0.95 | No false positives in test set of 500 known-clean messages |
| T5 | Author of removed message sees appeal button | Appeal routes case to Tier 2 |

---

### US-9.3: Tier 2 — Flag-and-Hold

**As a** moderator,
**I want** ambiguous messages to be held from delivery and queued for my review,
**so that** I can make the final decision with full context.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Message with confidence 0.65 (sarcasm, possible harassment) | Message withheld, author sees "under review" indicator |
| T2 | Message appears in moderation dashboard with context | Shows: flagged message, 10 surrounding messages, confidence score, explanation |
| T3 | Moderator clicks "Approve" | Message delivered to channel normally |
| T4 | Moderator clicks "Remove" | Message deleted, author notified |
| T5 | Moderation service times out (> 2s) | Message delivered with background check; if flagged retroactively, removed and moderator notified |

---

### US-9.4: Moderation Case Model

**As the** Moderation Service,
**I want** every moderation decision (AI or human) recorded as a `ModerationCase`,
**so that** there is a complete audit trail.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Tier 1 auto-resolve | ModerationCase created with `tier: auto_resolve`, `status: resolved` |
| T2 | Tier 2 flag | ModerationCase created with `tier: flag_hold`, `status: pending` |
| T3 | Moderator resolves Tier 2 case | `resolved_by`, `resolution`, and `resolved_at` populated |
| T4 | Cases are immutable after resolution | Attempted update returns 409 Conflict |

---

### US-9.5: Moderator Dashboard — Case List

**As a** moderator,
**I want** a dashboard showing all pending, resolved, and appealed moderation cases for my server,
**so that** I can manage moderation efficiently.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Dashboard loads for server with 50 pending cases | Cases displayed, sorted by recency, within 2s |
| T2 | Filter by status (pending / resolved / appealed) | Only matching cases shown |
| T3 | Filter by tier (Tier 1 / Tier 2) | Only matching tier shown |
| T4 | Search cases by user or keyword | Matching cases returned |
| T5 | User without `VIEW_MODERATION` permission accesses dashboard | 403 Forbidden |

---

### US-9.6: Moderator Dashboard — Case Detail & Actions

**As a** moderator,
**I want** to see a flagged message with full context and take one-click actions,
**so that** I can resolve cases in seconds, not minutes.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Click a pending case | Shows: flagged message, 10 surrounding messages, AI confidence, explanation, author history |
| T2 | Click "Approve" | Message delivered, case resolved, `moderation.resolved` event published |
| T3 | Click "Remove" | Message deleted, author notified, case resolved |
| T4 | Click "Warn" | Warning DM sent to author, case resolved |
| T5 | Click "Timeout" (select duration) | User muted for selected duration, case resolved |
| T6 | Click "Ban" | User banned from server, case resolved |
| T7 | Moderator provides feedback ("AI was correct" / "AI was wrong") | `feedback_correct` field updated, feeds into norm calibration |

---

### US-9.7: Appeal Flow

**As a** user whose message was removed,
**I want** to appeal the decision,
**so that** a human can review potential false positives.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | User clicks "Appeal" on auto-resolved removal | ModerationCase status changes to `appealed`, routed to Tier 2 queue |
| T2 | Moderator reviews appeal and approves | Message restored, author notified, case status = `resolved` |
| T3 | Moderator reviews appeal and upholds removal | Author notified that removal stands |
| T4 | Appeal on already-resolved Tier 2 case | Not allowed — only Tier 1 auto-resolves can be appealed |

---

### US-9.8: Community Norm Calibration (Seed)

**As the** Moderation Service,
**I want** to maintain a per-server norm model that adjusts based on moderator feedback,
**so that** moderation accuracy improves over time for each community.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Moderator overrides 10 AI decisions as "AI was wrong" | Norm model adjusts, similar content flagged with lower confidence in subsequent scans |
| T2 | Norm model does NOT lower thresholds for platform-universal violations | CSAM, credible threats, doxxing always flagged at maximum confidence regardless of server norms |
| T3 | Norm model recalibrates nightly | Updated model used for next day's moderation |
| T4 | Norm model changes are logged and reversible | Admin can view calibration history and revert to previous state |

---

### US-9.9: Moderation Audit Log

**As a** server owner,
**I want** an immutable audit log of all moderation actions,
**so that** I have accountability and can review moderation quality.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Tier 1 auto-resolve generates audit entry | Entry includes: message content (encrypted), action, confidence, timestamp |
| T2 | Tier 2 moderator action generates audit entry | Entry includes: moderator ID, action taken, feedback provided |
| T3 | Audit log is append-only | No API endpoint allows editing or deleting audit entries |
| T4 | Audit log retained for 2 years | Entries older than 2 years are archived, not deleted |

---

## Epic 10 — Notification & Digest Engine

**Goal:** Users receive AI-powered personalized digests summarizing relevant activity, with immediate alerts for direct mentions/replies only. Notification noise is reduced by default.

**Owner:** Backend — AI/ML

---

### US-10.1: Notification Classification Pipeline

**As the** Notification Service,
**I want** to classify every message as Tier 1 (immediate), Tier 2 (digest), or Tier 3 (silent) for each recipient,
**so that** notifications are relevant and non-intrusive.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | User is @mentioned | Tier 1 — immediate push notification |
| T2 | User's message is replied to | Tier 1 — immediate push notification |
| T3 | Message matches user's high-priority keyword | Tier 1 — immediate push notification |
| T4 | Message has moderate relevance score | Tier 2 — included in next digest |
| T5 | Message has low relevance score | Tier 3 — no notification, no digest inclusion |

---

### US-10.2: Notification Profile & Relevance Scoring

**As a** user,
**I want** the platform to learn what's relevant to me over time,
**so that** my notifications and digests improve without manual tuning.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | New user gets default relevance threshold (0.5) | Digest includes moderate+ relevance items |
| T2 | User consistently reads messages about "deployment" | Future deployment-related messages score higher |
| T3 | User marks digest item as "not relevant" | Similar items score lower in future digests |
| T4 | User marks digest item as "relevant" | Similar items score higher in future digests |
| T5 | Profile visible at GET `/users/@me/notifications/profile` | Returns current weights and threshold |

---

### US-10.3: Daily Digest Generation

**As a** user,
**I want** a structured daily digest delivered on my first login,
**so that** I can catch up on everything important in 5 minutes.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | User logs in after 12 hours away | Digest available, `DIGEST_READY` event pushed |
| T2 | Digest contains: decisions, blockers, pending-for-user, notable discussions | All categories present (empty categories omitted) |
| T3 | Each digest item has one-line summary + source link | Clicking link navigates to the source message/thread |
| T4 | Digest items ranked by personal relevance | Most relevant items first |
| T5 | Digest limited to top 15 items (configurable) | More than 15 eligible items → only top 15 included |
| T6 | User with `AI_DIGEST_ENABLED: false` | No digest generated |

---

### US-10.4: Digest Query Interface

**As a** user,
**I want** to ask questions about my digest ("did anyone mention the deployment?"),
**so that** I can find specific information without reading every item.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | POST `/users/@me/digest/query` with "did anyone mention deployment?" | Returns filtered digest items related to deployment |
| T2 | Query with "show me only blockers" | Returns only items categorized as blockers |
| T3 | Query with no matches | Returns "No matching items in your current digest" |

---

### US-10.5: Notification Preferences

**As a** user,
**I want** to configure my notification preferences (digest frequency, high-priority keywords, starred contacts),
**so that** I control how and when I'm notified.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Set digest frequency to "hourly" | Digest generated every hour instead of daily |
| T2 | Add "deployment" as high-priority keyword | Messages containing "deployment" become Tier 1 (immediate) |
| T3 | Star a contact | Messages from starred contact become Tier 1 |
| T4 | Remove high-priority keyword | Messages with that keyword revert to normal scoring |

---

### US-10.6: Mark as Caught Up

**As a** user,
**I want** to mark my digest as "caught up" and have unread counts cleared for digested channels,
**so that** the platform reflects what I've actually reviewed.

**Story Points:** 2

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Click "Mark all as caught up" | Unread counts cleared for all channels included in the digest |
| T2 | New messages arrive after marking caught up | New unread counts appear normally |
| T3 | Mark caught up without reading digest | Still clears counts (user's choice) |

---

### US-10.7: Immediate Notification Delivery

**As a** user,
**I want** Tier 1 notifications delivered as push notifications (web, desktop, mobile),
**so that** I see urgent messages immediately.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | @mention while user is on a different channel | Push notification with message preview, click navigates to the message |
| T2 | @mention while user is active in the same channel | No push notification (user is already seeing it) |
| T3 | @mention while user is offline (mobile push) | Mobile push notification delivered within 5s |
| T4 | Notification includes: server name, channel name, author, message preview | All fields present and formatted |

---

## Epic 11 — Web Client

**Goal:** Build the primary web SPA that delivers the full AIcord experience — server/channel navigation, real-time messaging, thread views, AI summaries, search, moderation dashboard, and digest UI.

**Owner:** Frontend — Web/Desktop

**Note:** This epic runs across all sprints (S2-S12), building incrementally as backend features become available.

---

### US-11.1: Application Shell & Navigation

**As a** user,
**I want** a sidebar with my servers, a channel list, and a main content area,
**so that** I can navigate the platform efficiently.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Load app after login | Server list in left sidebar, channels for selected server, main content area |
| T2 | Click a server | Channel list updates, first channel opens |
| T3 | Click a channel | Messages load in main area, channel is highlighted in sidebar |
| T4 | Unread indicators | Channels with unread messages have badge/bold styling |
| T5 | Responsive at 1024px and above | Layout doesn't break at standard desktop widths |

---

### US-11.2: Message List & Composition

**As a** user,
**I want** to view messages in a scrollable feed and compose new messages in an input area,
**so that** I can participate in conversations.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Messages render with author, avatar, timestamp, and content | All fields displayed correctly |
| T2 | New message arrives via WebSocket | Appended to feed in real time, auto-scrolls if user is at bottom |
| T3 | User scrolls up to view history | Auto-scroll disabled, "New messages" indicator appears |
| T4 | Compose and send a message | Message appears immediately (optimistic UI), confirmed by server |
| T5 | Reply to a message | Compose area shows reply preview, sent message renders as reply |
| T6 | Edit own message | Inline edit mode, save updates the message |
| T7 | Delete own message | Message removed from feed |

---

### US-11.3: Thread View

**As a** user,
**I want** to open a thread in a side panel and see its messages and summary,
**so that** I can follow focused conversations.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Click "Start Thread" on a message | Thread created, side panel opens |
| T2 | Thread side panel shows messages + summary (if exists) | Summary pinned at top with AI badge |
| T3 | Post message in thread | Message appears in thread panel, `message_count` updates |
| T4 | Close thread panel | Returns to main channel view |
| T5 | Thread with topic segments (50+ messages) | Collapsible sections rendered with headers |

---

### US-11.4: Presence & Typing Indicators

**As a** user,
**I want** to see online/idle/offline status in the member sidebar and typing indicators in the message area,
**so that** I know who's active.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Member sidebar shows green dot for online, yellow for idle, gray for offline | Correct status for each member |
| T2 | User typing in channel | "User is typing..." indicator appears for other members |
| T3 | Multiple users typing | "User1, User2, User3 are typing..." |
| T4 | User stops typing for 8s | Indicator disappears |

---

### US-11.5: File Uploads & Previews

**As a** user,
**I want** to drag-and-drop or click-to-upload files, and see inline previews for images,
**so that** I can share content easily.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Drag image onto compose area | Upload preview shown, click send attaches to message |
| T2 | Click attach button and select file | Same upload flow |
| T3 | Image attachment in message | Inline thumbnail rendered (click to expand) |
| T4 | Non-image attachment (PDF, ZIP) | File icon with name and download link |
| T5 | Upload progress indicator | Progress bar during upload |

---

### US-11.6: AI Summary Display

**As a** user viewing a thread,
**I want** the AI summary rendered as a structured card at the top with a clear AI label,
**so that** I can quickly get the gist and know it's AI-generated.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Thread with summary | Card shows: question, key points, conclusion, action items |
| T2 | AI badge/label visible | "AI Summary" label with distinct visual styling |
| T3 | "About this AI content" expandable | Shows model used, confidence, source message range |
| T4 | "Flag as inaccurate" button | Opens feedback form |
| T5 | Summary updated | Card updates in real time via `THREAD_SUMMARY_UPDATE` event |

---

### US-11.7: Search UI

**As a** user,
**I want** a search bar where I can type natural-language queries and see synthesized results,
**so that** I can find information quickly.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Type query and press Enter | Loading indicator, then synthesized answer with citations |
| T2 | Click a citation link | Navigates to the source message in its channel/thread |
| T3 | Toggle "Show raw results" | Switches to paginated raw message list |
| T4 | No results | "No results found" message (not an empty page) |
| T5 | Search respects current server context | Results only from the active server |
| T6 | Search keyboard shortcut (Ctrl/Cmd + K) | Opens search modal |

---

### US-11.8: Moderation Dashboard UI

**As a** moderator,
**I want** a dedicated dashboard view with case list, filtering, and one-click actions,
**so that** I can moderate efficiently.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Navigate to moderation dashboard | Case list loads with pending cases first |
| T2 | Click a case | Detail panel shows flagged message, context, confidence, explanation, actions |
| T3 | One-click Approve/Remove/Warn/Timeout/Ban | Action executes, case resolved, list updates |
| T4 | Feedback buttons ("AI was correct" / "AI was wrong") | Feedback recorded |
| T5 | Dashboard only visible to users with `VIEW_MODERATION` | Hidden from regular members |

---

### US-11.9: Digest UI

**As a** user,
**I want** a dedicated digest view showing my personalized summary with category filters and query capability,
**so that** I can catch up quickly.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Digest notification badge on login | "Digest ready" indicator in UI |
| T2 | Open digest | Structured list: decisions, blockers, pending-for-me, notable — each with one-line summary + link |
| T3 | Click digest item link | Navigates to source message/thread |
| T4 | Query bar at top of digest | Type "deployment" → filtered results |
| T5 | "Mark all caught up" button | Unread counts cleared, digest marked as read |

---

### US-11.10: AI Content Visual Treatment

**As a** user,
**I want** AI-generated content (summaries, search answers, agent messages, moderation notices) to be visually distinct from human content,
**so that** I always know what was written by AI.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | AI-generated thread summary | Distinct card with AI badge, different background color or border |
| T2 | Search synthesized answer | "AI Answer" label, distinct styling |
| T3 | Moderation notice to user | "Message removed by AI moderation" with distinct styling |
| T4 | AI content is distinguishable without relying on color alone | Badge text or icon present for accessibility |

---

### US-11.11: WebSocket State Management

**As a** frontend developer,
**I want** a robust local state store synced via WebSocket events with optimistic updates and deduplication,
**so that** the UI is fast and consistent.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Send message → optimistic render → server confirmation | Message appears instantly, no flicker on confirmation |
| T2 | Server sends duplicate event | Message appears only once (client-side dedup by ID) |
| T3 | WebSocket disconnects and reconnects | Missed events replayed, state consistent, no gaps |
| T4 | Switch between servers | State for inactive servers retained in memory, no re-fetch |
| T5 | Channel message window (max 200 in memory) | Older messages evicted, scroll-up triggers history load |

---

### US-11.12: Accessibility Compliance

**As a** user with accessibility needs,
**I want** the web client to meet WCAG 2.1 AA standards,
**so that** I can use the platform with screen readers, keyboard navigation, and high contrast.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Navigate all interactive elements with keyboard only | All reachable, focus visible |
| T2 | Screen reader announces messages, summaries, notifications | Content is properly labeled with ARIA attributes |
| T3 | Color contrast ratios | All text and interactive elements meet AA (4.5:1 normal, 3:1 large) |
| T4 | AI content labels | Perceivable without color — text label or icon present |
| T5 | Automated accessibility audit (axe or equivalent) | 0 critical or serious violations |

---

## Epic 12 — Desktop & Mobile Clients

**Goal:** Deliver desktop (Electron) and mobile (React Native) clients that provide the same core experience as the web client.

**Owner:** Frontend — Mobile + Frontend — Web/Desktop

---

### US-12.1: Desktop Electron Wrapper

**As a** desktop user,
**I want** a native desktop application that wraps the web client with system tray, notifications, and auto-update,
**so that** I can use AIcord without a browser.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Launch desktop app | Web client loads in native window |
| T2 | Minimize to system tray | App remains in tray, notifications still delivered |
| T3 | OS-level push notification (Tier 1 mention) | Native notification with server/channel/author/preview |
| T4 | Auto-update on new version | User prompted to update, update installs without data loss |

---

### US-12.2: Mobile — Core Messaging

**As a** mobile user,
**I want** to view servers/channels, send/receive messages, and participate in threads,
**so that** I can stay connected on the go.

**Story Points:** 13

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Server/channel navigation | Tab or drawer navigation on mobile |
| T2 | Real-time messages via WebSocket | Messages appear in real time |
| T3 | Send message | Optimistic render + server confirmation |
| T4 | Thread view | Opens in full-screen view |
| T5 | Pull-to-refresh | Loads latest messages |
| T6 | Offline resilience | Cached messages visible while offline, queued sends on reconnect |

---

### US-12.3: Mobile — Push Notifications

**As a** mobile user,
**I want** push notifications for Tier 1 events (mentions, replies),
**so that** I don't miss important messages.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | @mention while app is backgrounded | Push notification with preview, tap opens message |
| T2 | @mention while app is foregrounded on a different channel | In-app notification banner, tap navigates |
| T3 | Notification settings (mute per server/channel) | Respected by push delivery |
| T4 | Notification delivery latency | < 5s from message send to push arrival |

---

### US-12.4: Mobile — Search & Digest

**As a** mobile user,
**I want** to access search and my daily digest from the mobile app,
**so that** I have the full AI experience on mobile.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Search via top bar | Same natural-language search with synthesized answers |
| T2 | Digest accessible from a tab or menu | Structured digest view with links |
| T3 | Digest query on mobile | Text input filters digest items |

---

### US-12.5: Mobile — AI Content Display

**As a** mobile user,
**I want** AI summaries, search answers, and moderation notices styled consistently with the web client,
**so that** the experience is familiar across platforms.

**Story Points:** 3

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Thread summary card on mobile | Same structure as web (question, key points, conclusion, AI badge) |
| T2 | Search synthesized answer on mobile | Same format with citations |
| T3 | AI content visually distinct on mobile | Badge/label present, accessible without color dependence |

---

## Epic 13 — Observability, Security & Launch Readiness

**Goal:** Establish monitoring, alerting, security hardening, rate limiting, and incident response capabilities. Bring the platform to production readiness.

**Owner:** All engineers (shared) + Flex/DevOps

---

### US-13.1: Structured Logging Across Services

**As an** operator,
**I want** all services to emit structured JSON logs with correlation IDs,
**so that** I can trace requests across the entire system.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Send a message end-to-end | All services log entries with the same correlation ID |
| T2 | Log entries include service name, timestamp, level, message | All fields present in JSON |
| T3 | PII is scrubbed from logs | No email, password, or message content in logs |
| T4 | Logs searchable in centralized logging system | Query by correlation ID returns full trace |

---

### US-13.2: Metrics & Dashboards

**As an** operator,
**I want** dashboards showing request rate, error rate, latency, and saturation for every service, plus AI-specific metrics,
**so that** I can monitor platform health at a glance.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Platform overview dashboard | Shows all service health, latency p50/p95/p99, error rates |
| T2 | AI Pipeline dashboard | Shows tokens consumed, inference latency, cache hit rate, cost per request |
| T3 | Per-server dashboard | Shows message volume, AI usage, moderation stats |
| T4 | Dashboards auto-refresh | Data is < 60s stale |

---

### US-13.3: SLO-Based Alerting

**As an** on-call engineer,
**I want** alerts that fire when SLO burn rates indicate a risk of breaching availability or latency targets,
**so that** I can respond before users are affected.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Messaging latency exceeds p95 target for 5 minutes | Alert fires with service, metric, and severity |
| T2 | AI Pipeline error rate exceeds 5% for 10 minutes | Alert fires |
| T3 | Daily AI cost exceeds budget by 20% | Cost alert fires |
| T4 | Alert delivered to on-call channel (Slack/PagerDuty/etc.) | Delivered within 60s of condition met |

---

### US-13.4: Distributed Tracing

**As an** engineer debugging a latency issue,
**I want** distributed tracing across the full request lifecycle,
**so that** I can identify which service is the bottleneck.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Send a message → view trace | Trace shows: client → gateway → messaging service → event bus → AI pipeline → response |
| T2 | Each span includes service name, duration, and status | All spans complete and accurate |
| T3 | Trace for a search query | Shows: gateway → search service → vector store → AI pipeline (synthesis) → response |

---

### US-13.5: Rate Limiting

**As the** API Gateway,
**I want** to enforce rate limits per user, per server, and per application,
**so that** no single actor can overwhelm the system.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | User sends 100 messages/minute (exceeds limit) | 429 Too Many Requests after limit reached |
| T2 | Rate limit headers in response | `X-RateLimit-Limit`, `X-RateLimit-Remaining`, `X-RateLimit-Reset` present |
| T3 | Slowmode on a channel (e.g., 10s) | User cannot send more than 1 message per 10s in that channel |
| T4 | Rate limits apply per user, not globally | User A hitting limit doesn't affect User B |

---

### US-13.6: Security Hardening

**As a** security engineer,
**I want** TLS 1.3 everywhere, input validation at the gateway, encrypted storage, and abuse prevention measures,
**so that** the platform is secure for launch.

**Story Points:** 8

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | All client-server traffic uses TLS 1.3 | Verified via SSL Labs scan (A+ rating) |
| T2 | All service-to-service traffic uses TLS | No plaintext internal communication |
| T3 | XSS payload in message content | Sanitized, script does not execute on any client |
| T4 | SQL injection in API parameter | Rejected by input validation, no DB impact |
| T5 | Moderation content encrypted at rest | Application-layer encryption verified |
| T6 | Secrets are not in code, config, or env vars | Secrets pulled from centralized secrets manager |

---

### US-13.7: GDPR Data Export & Deletion

**As a** user,
**I want** to export all my data and request account deletion,
**so that** my privacy rights are respected.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Request data export | Full JSON export of user data delivered within 72 hours |
| T2 | Export includes: messages, profile, notification preferences, KB contributions | All data types present |
| T3 | Request account deletion | Account anonymized within 30 days, confirmation email sent |
| T4 | After deletion, user's messages show "Deleted User" as author | No identifying information remains |
| T5 | KB entries derived from deleted user's messages | Flagged for review, regenerated without deleted content |

---

### US-13.8: Launch Readiness Checklist

**As the** engineering team,
**I want** a verified launch readiness checklist covering all operational requirements,
**so that** we ship with confidence.

**Story Points:** 5

**Acceptance Tests:**
| # | Test | Expected Result |
|---|------|-----------------|
| T1 | Load test: 10,000 concurrent users, 5,000 messages/second | Message latency < 100ms (p95), zero data loss |
| T2 | Chaos test: kill AI Pipeline | Messaging continues normally, AI features show "temporarily unavailable" |
| T3 | Chaos test: kill 1 of 3 DB replicas | Automatic failover, < 30s write unavailability |
| T4 | Incident response runbook exists | Documented for each failure mode in spec section 18.3 |
| T5 | On-call rotation established | At least 2 engineers on primary/secondary rotation |
| T6 | Rollback procedure tested | Production can be rolled back to previous version in < 2 minutes |
| T7 | All SLOs have corresponding alerts | Verified: messaging, search, moderation, AI pipeline, voice |
| T8 | Security scan passes | No critical or high vulnerabilities in dependencies or infrastructure |

---

## Sprint Backlog

### Sprint 1 (Weeks 1-2) — Infrastructure Bootstrap

**Capacity:** 6 engineers x 2 weeks = ~120 story points available (assuming ~10 pts/dev/sprint)

| Story | Points | Assigned To | Dependencies |
|-------|:------:|-------------|-------------|
| US-1.1: Container Orchestration | 8 | Backend-Msg 1 | — |
| US-1.2: CI/CD Pipeline | 8 | Backend-Msg 2 | — |
| US-1.3: Data Store Provisioning | 8 | Backend-AI 1 | — |
| US-1.4: Event Bus Setup | 5 | Backend-AI 2 | — |
| US-1.5: Dev Environment Parity | 5 | Frontend-Web | US-1.1 (partial) |
| US-1.6: Service Template | 3 | Frontend-Mobile | US-1.1 |
| US-2.1: Email Registration | 5 | Backend-Msg 1 | US-1.3 |
| US-2.2: Email Login | 3 | Backend-Msg 1 | US-2.1 |
| US-13.1: Structured Logging | 5 | Backend-AI 1 | US-1.6 |
| **Sprint Total** | **50** | | |

**Sprint Goal:** All infrastructure provisioned. Dev environments working. Auth registration/login functional. Service template and logging standards established.

---

### Sprint 2 (Weeks 3-4) — Core Messaging Begins

| Story | Points | Assigned To | Dependencies |
|-------|:------:|-------------|-------------|
| US-2.3: Token Refresh | 5 | Backend-Msg 1 | US-2.2 |
| US-2.4: OAuth Login | 5 | Backend-Msg 1 | US-2.2 |
| US-2.6: Gateway Auth Middleware | 5 | Backend-Msg 2 | US-2.2 |
| US-2.7: User Profile | 3 | Backend-Msg 2 | US-2.1 |
| US-3.1: Create Server | 3 | Backend-AI 1 | US-1.3 |
| US-3.2: Join & Leave Server | 3 | Backend-AI 1 | US-3.1 |
| US-4.1: WebSocket Connection | 8 | Backend-AI 2 | US-2.6 |
| US-4.2: Send Message | 5 | Backend-AI 2 | US-4.1 |
| US-11.1: App Shell & Navigation | 8 | Frontend-Web | US-2.6 |
| US-11.2: Message List & Composition | 8 | Frontend-Mobile | US-4.2 (mock OK) |
| **Sprint Total** | **53** | | |

**Sprint Goal:** Users can register, login (email + OAuth), create/join servers, and send messages via WebSocket. Web client shell with basic messaging.

---

### Sprint 3 (Weeks 5-6) — Core Messaging + Threads + Permissions

| Story | Points | Assigned To | Dependencies |
|-------|:------:|-------------|-------------|
| US-3.3: Channel CRUD | 5 | Backend-Msg 1 | US-3.1 |
| US-3.4: Channel Categories | 3 | Backend-Msg 1 | US-3.3 |
| US-3.5: Thread Creation | 5 | Backend-Msg 2 | US-4.2 |
| US-4.3: Edit Message | 3 | Backend-Msg 2 | US-4.2 |
| US-4.4: Delete Message | 3 | Backend-Msg 2 | US-4.2 |
| US-5.1: Role CRUD | 5 | Backend-AI 1 | US-3.1 |
| US-5.2: Assign/Remove Roles | 3 | Backend-AI 1 | US-5.1 |
| US-5.3: Channel Permission Overrides | 5 | Backend-AI 2 | US-5.1 |
| US-11.3: Thread View | 5 | Frontend-Web | US-3.5 |
| US-11.4: Presence & Typing Indicators | 3 | Frontend-Mobile | US-4.7, US-4.8 |
| US-4.5: Message Replies | 3 | Backend-Msg 1 | US-4.2 |
| US-4.7: Typing Indicators | 2 | Backend-AI 2 | US-4.1 |
| **Sprint Total** | **45** | | |

**Sprint Goal:** Full channel/thread CRUD. Edit/delete/reply messages. Role and permission system functional. Thread view in web client.

---

### Sprint 4 (Weeks 7-8) — Milestone 1 Complete: Core Messaging

| Story | Points | Assigned To | Dependencies |
|-------|:------:|-------------|-------------|
| US-4.6: File Attachments | 5 | Backend-Msg 1 | US-4.2 |
| US-4.8: Presence System | 5 | Backend-Msg 2 | US-4.1 |
| US-4.9: Unread Tracking | 5 | Backend-Msg 2 | US-4.2 |
| US-4.10: Message Ordering & Dedup | 5 | Backend-Msg 1 | US-4.2 |
| US-5.4: Permission Eval at Runtime | 5 | Backend-AI 1 | US-5.3 |
| US-5.6: Permission-Aware API | 3 | Backend-AI 1 | US-5.4 |
| US-3.6: Message Reactions | 3 | Backend-AI 2 | US-4.2 |
| US-3.7: Server Settings & AI Config | 3 | Backend-AI 2 | US-3.1 |
| US-11.5: File Uploads & Previews | 5 | Frontend-Web | US-4.6 |
| US-11.11: WS State Management | 8 | Frontend-Mobile | US-4.1 |
| US-2.5: TOTP 2FA | 5 | Backend-Msg 1 | US-2.2 |
| **Sprint Total** | **52** | | |

**Sprint Goal:** **Milestone 1 complete.** Full messaging experience: send/edit/delete/reply/react, file uploads, presence, unread tracking, permissions enforced. Web client fully functional for messaging.

---

### Sprint 5 (Weeks 9-10) — AI Foundation Begins

| Story | Points | Assigned To | Dependencies |
|-------|:------:|-------------|-------------|
| US-6.1: AI Pipeline Scaffold | 5 | Backend-AI 1 | US-1.4 |
| US-6.2: Model Registry & Router | 8 | Backend-AI 1 | US-6.1 |
| US-6.3: Embedding Generation | 8 | Backend-AI 2 | US-6.1 |
| US-6.4: Inference Cache | 5 | Backend-AI 2 | US-6.1 |
| US-3.8: Per-Channel AI Config | 3 | Backend-Msg 1 | US-3.7 |
| US-5.5: AI Permission Flags | 3 | Backend-Msg 1 | US-5.4 |
| US-13.2: Metrics & Dashboards | 5 | Backend-Msg 2 | US-13.1 |
| US-12.1: Desktop Electron Wrapper | 5 | Frontend-Web | US-11.1 |
| US-12.2: Mobile Core Messaging | 13 | Frontend-Mobile | US-11.11 |
| **Sprint Total** | **55** | | |

**Sprint Goal:** AI Pipeline operational. Embeddings generated for all messages. Inference cache and model routing working. Desktop client shipping. Mobile messaging MVP started.

---

### Sprint 6 (Weeks 11-12) — Milestone 2 Complete: AI Foundation

| Story | Points | Assigned To | Dependencies |
|-------|:------:|-------------|-------------|
| US-6.5: Tiered Latency Enforcement | 5 | Backend-AI 1 | US-6.2 |
| US-6.6: Per-Server Cost Governor | 5 | Backend-AI 1 | US-6.2 |
| US-6.7: Token Usage Tracking | 3 | Backend-AI 2 | US-6.2 |
| US-6.8: Graceful Degradation | 5 | Backend-AI 2 | US-6.1 |
| US-13.3: SLO-Based Alerting | 5 | Backend-Msg 1 | US-13.2 |
| US-13.4: Distributed Tracing | 5 | Backend-Msg 1 | US-13.1 |
| US-13.5: Rate Limiting | 5 | Backend-Msg 2 | US-2.6 |
| US-11.10: AI Content Visual Treatment | 3 | Frontend-Web | — |
| US-12.3: Mobile Push Notifications | 5 | Frontend-Mobile | US-12.2 |
| **Sprint Total** | **41** | | |

**Sprint Goal:** **Milestone 2 complete.** AI Pipeline fully operational with tiered latency, cost controls, graceful degradation. Monitoring/alerting/tracing/rate-limiting operational. Mobile push notifications working.

---

### Sprint 7 (Weeks 13-14) — Summarization + Search Begins

| Story | Points | Assigned To | Dependencies |
|-------|:------:|-------------|-------------|
| US-7.1: Auto-Summary on Message Count | 5 | Backend-AI 1 | US-6.2 |
| US-7.2: Auto-Summary on Inactivity | 3 | Backend-AI 1 | US-7.1 |
| US-7.3: On-Demand Summary | 3 | Backend-AI 1 | US-7.1 |
| US-8.1: Search Index Setup | 8 | Backend-AI 2 | US-6.3 |
| US-8.2: NL Query Understanding | 8 | Backend-AI 2 | US-8.1 |
| US-7.4: Summary Structure & Metadata | 5 | Backend-Msg 1 | US-7.1 |
| US-8.3: Hybrid Retrieval | 5 | Backend-Msg 2 | US-8.1 |
| US-11.6: AI Summary Display | 5 | Frontend-Web | US-7.1 |
| US-11.7: Search UI (start) | 8 | Frontend-Mobile | US-8.2 |
| **Sprint Total** | **50** | | |

**Sprint Goal:** Thread summarization working (auto + on-demand). Search indices populated. Query understanding parsing natural-language queries. Web client renders summaries.

---

### Sprint 8 (Weeks 15-16) — Milestone 3 Complete: Summarization + Search

| Story | Points | Assigned To | Dependencies |
|-------|:------:|-------------|-------------|
| US-7.5: Re-Summarization | 5 | Backend-AI 1 | US-7.1 |
| US-7.6: User Feedback on Summaries | 3 | Backend-AI 1 | US-7.4 |
| US-7.7: Topic Segmentation | 5 | Backend-AI 1 | US-7.1 |
| US-8.4: Permission-Aware Filtering | 5 | Backend-AI 2 | US-8.1, US-5.4 |
| US-8.5: Answer Synthesis | 8 | Backend-AI 2 | US-8.2 |
| US-8.6: Authority-Weighted Ranking | 3 | Backend-Msg 1 | US-8.3 |
| US-8.7: Recency Decay | 2 | Backend-Msg 1 | US-8.3 |
| US-8.8: Search Performance | 3 | Backend-Msg 2 | US-8.5 |
| US-11.7: Search UI (complete) | 0 | Frontend-Web | (continued from S7) |
| US-12.4: Mobile Search & Digest | 5 | Frontend-Mobile | US-8.5, US-10.3 |
| **Sprint Total** | **39** | | |

**Sprint Goal:** **Milestone 3 complete.** Full summarization (auto, on-demand, re-summarization, segmentation). Full search (hybrid retrieval, answer synthesis, authority ranking, permissions). Search UI complete on web and mobile.

---

### Sprint 9 (Weeks 17-18) — Moderation Begins

| Story | Points | Assigned To | Dependencies |
|-------|:------:|-------------|-------------|
| US-9.1: Moderation Pipeline Integration | 5 | Backend-AI 1 | US-6.2 |
| US-9.2: Tier 1 Auto-Resolve | 8 | Backend-AI 1 | US-9.1 |
| US-9.3: Tier 2 Flag-and-Hold | 8 | Backend-AI 2 | US-9.1 |
| US-9.4: Moderation Case Model | 3 | Backend-AI 2 | US-9.1 |
| US-9.7: Appeal Flow | 3 | Backend-Msg 1 | US-9.2 |
| US-9.9: Moderation Audit Log | 3 | Backend-Msg 1 | US-9.4 |
| US-11.8: Moderation Dashboard UI (start) | 8 | Frontend-Web | US-9.4 |
| US-12.5: Mobile AI Content Display | 3 | Frontend-Mobile | US-11.10 |
| **Sprint Total** | **41** | | |

**Sprint Goal:** Moderation pipeline operational. Tier 1 auto-resolve and Tier 2 flag-and-hold working end-to-end. Appeal flow implemented. Dashboard UI started.

---

### Sprint 10 (Weeks 19-20) — Milestone 4 Complete: Moderation

| Story | Points | Assigned To | Dependencies |
|-------|:------:|-------------|-------------|
| US-9.5: Moderator Dashboard — Case List | 5 | Backend-AI 1 | US-9.4 |
| US-9.6: Dashboard Detail & Actions | 5 | Backend-AI 1 | US-9.5 |
| US-9.8: Community Norm Calibration | 8 | Backend-AI 2 | US-9.2, US-9.3 |
| US-11.8: Moderation Dashboard UI (complete) | 0 | Frontend-Web | (continued from S9) |
| US-13.6: Security Hardening | 8 | Backend-Msg 1 | — |
| US-13.7: GDPR Data Export & Deletion | 5 | Backend-Msg 2 | US-2.1 |
| US-11.12: Accessibility Compliance | 5 | Frontend-Mobile | — |
| **Sprint Total** | **36** | | |

**Sprint Goal:** **Milestone 4 complete.** Full moderation: Tier 1 + 2, dashboard with actions, norm calibration, appeal flow, audit logs. Security hardening and GDPR compliance implemented.

---

### Sprint 11 (Weeks 21-22) — Digest + Polish Begins

| Story | Points | Assigned To | Dependencies |
|-------|:------:|-------------|-------------|
| US-10.1: Notification Classification | 5 | Backend-AI 1 | US-6.2 |
| US-10.2: Relevance Scoring | 8 | Backend-AI 1 | US-10.1 |
| US-10.3: Daily Digest Generation | 8 | Backend-AI 2 | US-10.2 |
| US-10.5: Notification Preferences | 3 | Backend-Msg 1 | US-10.1 |
| US-10.7: Immediate Notification Delivery | 5 | Backend-Msg 2 | US-10.1 |
| US-11.9: Digest UI | 5 | Frontend-Web | US-10.3 |
| US-10.4: Digest Query | 5 | Frontend-Mobile | US-10.3 |
| **Sprint Total** | **39** | | |

**Sprint Goal:** Notification classification and relevance scoring working. Daily digest generation operational. Digest UI on web. Push notifications for Tier 1 events.

---

### Sprint 12 (Weeks 23-24) — Milestone 5 Complete: Digest + Polish

| Story | Points | Assigned To | Dependencies |
|-------|:------:|-------------|-------------|
| US-10.6: Mark as Caught Up | 2 | Backend-AI 1 | US-10.3 |
| Polish: Summarization edge cases | 3 | Backend-AI 1 | US-7.* |
| Polish: Search accuracy tuning | 5 | Backend-AI 2 | US-8.* |
| Polish: Moderation threshold tuning | 3 | Backend-AI 2 | US-9.* |
| Polish: Client UX bug fixes | 5 | Frontend-Web | — |
| Polish: Mobile UX bug fixes | 5 | Frontend-Mobile | — |
| Polish: Performance optimization | 5 | Backend-Msg 1 | — |
| Polish: API error message cleanup | 3 | Backend-Msg 2 | — |
| **Sprint Total** | **31** | | |

**Sprint Goal:** **Milestone 5 complete.** All Phase 1 features polished. Edge cases handled. Performance optimized. UX refined across all clients.

---

### Sprint 13 (Weeks 25-26) — Milestone 6: Launch

| Story | Points | Assigned To | Dependencies |
|-------|:------:|-------------|-------------|
| US-13.8: Launch Readiness Checklist | 5 | All | All prior stories |
| Load testing (10K concurrent, 5K msg/s) | 5 | Backend-Msg 1 + 2 | — |
| Chaos testing (service failure scenarios) | 5 | Backend-AI 1 + 2 | — |
| Incident response runbook | 3 | Backend-Msg 1 | — |
| On-call rotation setup | 2 | All | — |
| Final security scan | 3 | Backend-AI 1 | — |
| Rollback procedure verification | 2 | Backend-Msg 2 | — |
| **Sprint Total** | **25** | | |

**Sprint Goal:** **Launch.** All readiness criteria verified. Load and chaos tests passed. Incident response operational. Public beta begins.

---

## Risk Register

| # | Risk | Impact | Mitigation | Sprint to Monitor |
|---|------|--------|-----------|------------------|
| R1 | AI Pipeline latency exceeds tier targets under load | Search and summarization feel slow, user trust erodes | Aggressive caching (US-6.4), tiered models (US-6.2), load testing in S13 | S5-S6, S13 |
| R2 | Moderation false positive rate too high at launch | Good content removed, user frustration, community backlash | Conservative thresholds at launch, rapid norm calibration (US-9.8), easy appeal (US-9.7) | S9-S10 |
| R3 | WebSocket scalability bottleneck at 10K+ concurrent users | Messaging latency degrades, connections drop | Horizontal Gateway scaling, presence optimization for large servers (US-4.8) | S4, S13 |
| R4 | Embedding generation backlog during traffic spikes | Search and summarization work with stale data | Batch optimization (US-6.3), queue monitoring, background catch-up | S5-S6 |
| R5 | Mobile app delayed due to platform complexity | Launch without mobile, reduced TAM | Mobile MVP scoped to core messaging + notifications (US-12.2, 12.3), defer search/digest if needed | S5-S8 |
| R6 | Team velocity lower than estimated (5-8 devs bandwidth) | Features slip, launch delayed | Buffer sprint (S13 has 25 pts capacity), polish stories are droppable, flex slots unfilled = scope cut | Every sprint |
| R7 | Search synthesis hallucinates or cites wrong sources | User trust destroyed for a core feature | "No results" fallback when confidence is low (US-8.5 T3), source citation verification, human testing | S7-S8 |
| R8 | GDPR compliance gaps discovered late | Legal exposure, launch blocked | GDPR stories scheduled early-mid (US-13.7 in S10), compliance review at M5 | S10-S12 |
