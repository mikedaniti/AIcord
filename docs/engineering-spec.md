# AIcord — Software Engineering Specification

**Version:** 1.0
**Date:** 2026-03-28
**Status:** Draft
**Source:** [Vision Document](./vision.md)

---

## Table of Contents

1. [Overview](#1-overview)
2. [System Architecture](#2-system-architecture)
3. [Core Domain Model](#3-core-domain-model)
4. [Service Decomposition](#4-service-decomposition)
5. [Messaging Engine](#5-messaging-engine)
6. [AI Inference Pipeline](#6-ai-inference-pipeline)
7. [Thread Summarization](#7-thread-summarization)
8. [Semantic Search](#8-semantic-search)
9. [Knowledge Base](#9-knowledge-base)
10. [Moderation System](#10-moderation-system)
11. [AI Agents Framework](#11-ai-agents-framework)
12. [Notification & Digest Engine](#12-notification--digest-engine)
13. [Voice & Multimodal](#13-voice--multimodal)
14. [Developer & Integration Platform](#14-developer--integration-platform)
15. [Authentication, Authorization & Permissions](#15-authentication-authorization--permissions)
16. [Data Storage & Retention](#16-data-storage--retention)
17. [Privacy & Compliance](#17-privacy--compliance)
18. [Observability & Reliability](#18-observability--reliability)
19. [Security](#19-security)
20. [Client Architecture](#20-client-architecture)
21. [API Specification Overview](#21-api-specification-overview)
22. [Non-Functional Requirements](#22-non-functional-requirements)
23. [Phase 1 Scope & Milestones](#23-phase-1-scope--milestones)
24. [Glossary](#24-glossary)

---

## 1. Overview

### 1.1 Purpose

This document translates the AIcord Vision Document into an actionable software engineering specification. It defines system architecture, service boundaries, data models, API contracts, non-functional requirements, and implementation constraints that engineering teams use to build the platform.

### 1.2 Scope

This spec covers the full platform architecture with detailed implementation guidance for **Phase 1 (Foundation)** — real-time messaging, thread summarization, semantic search, basic AI moderation, and personalized digests. Phase 2 and Phase 3 features are architecturally accounted for (extension points, schema design, service boundaries) but not specified at implementation detail.

### 1.3 Design Tenets

These tenets resolve ambiguity when the spec is silent on a decision:

1. **Messaging first.** The messaging core must never depend on AI services. AI enhances messaging; messaging does not require AI.
2. **Degrade gracefully.** Every AI feature has a defined fallback: silent removal, cached result, or "temporarily unavailable" indicator. No user-facing error states from AI failures.
3. **Isolate by server.** Server data is logically isolated at every layer — storage, caching, inference context, and permissions. Cross-server data access requires explicit, auditable opt-in.
4. **Design for 10x.** Every capacity decision targets 10x current requirements. If launch target is 100K concurrent users, the architecture must support 1M without a rewrite.
5. **AI is a layer, not a monolith.** AI capabilities are delivered by independent, replaceable services behind stable interfaces. Swapping a summarization model or search embedding does not require changes outside the AI layer.

---

## 2. System Architecture

### 2.1 High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                          CLIENTS                                │
│     Web (SPA)  ·  Desktop (Electron)  ·  Mobile (RN)  ·  CLI   │
└──────────────────────────┬──────────────────────────────────────┘
                           │ HTTPS / WSS
                           ▼
┌─────────────────────────────────────────────────────────────────┐
│                       API GATEWAY                               │
│         Rate limiting · Auth · Routing · Load balancing          │
└──────┬──────────┬──────────┬──────────┬──────────┬──────────────┘
       │          │          │          │          │
       ▼          ▼          ▼          ▼          ▼
┌──────────┐┌──────────┐┌──────────┐┌──────────┐┌──────────────┐
│ Messaging││  Search  ││Moderation││  Agents  ││ Notification │
│ Service  ││ Service  ││ Service  ││ Service  ││   Service    │
└────┬─────┘└────┬─────┘└────┬─────┘└────┬─────┘└──────┬───────┘
     │           │           │           │             │
     ▼           ▼           ▼           ▼             ▼
┌─────────────────────────────────────────────────────────────────┐
│                     EVENT BUS (Message Broker)                  │
│              Pub/Sub · Event sourcing · Fan-out                  │
└──────┬──────────┬──────────┬──────────┬──────────┬──────────────┘
       │          │          │          │          │
       ▼          ▼          ▼          ▼          ▼
┌──────────┐┌──────────┐┌──────────┐┌──────────┐┌──────────────┐
│ AI       ││Knowledge ││  Voice   ││ Identity ││   Media      │
│ Pipeline ││  Base    ││ Service  ││ Service  ││   Service    │
└────┬─────┘└────┬─────┘└────┬─────┘└────┬─────┘└──────┬───────┘
     │           │           │           │             │
     ▼           ▼           ▼           ▼             ▼
┌─────────────────────────────────────────────────────────────────┐
│                       DATA LAYER                                │
│  Primary DB · Document Store · Vector Store · Object Storage    │
│  Cache Layer · Time-Series DB                                   │
└─────────────────────────────────────────────────────────────────┘
```

### 2.2 Communication Patterns

| Pattern | Used For | Protocol |
|---------|----------|----------|
| **Request-Response** | REST API calls, CRUD operations | HTTPS |
| **Persistent Connection** | Real-time messages, presence, typing indicators | WebSocket (WSS) |
| **Pub/Sub Events** | Service-to-service communication, fan-out, AI trigger events | Message broker |
| **Streaming** | Voice data, live transcription, AI response streaming | WebSocket / WebRTC |
| **Batch** | Digest generation, knowledge base indexing, analytics | Scheduled workers |

### 2.3 Deployment Model

- **Container-orchestrated** — all services run as containerized workloads in a managed orchestration platform.
- **Multi-region** — at minimum two regions at launch for latency and redundancy, with data residency controls per server.
- **Environment parity** — development, staging, and production environments are structurally identical; differences are limited to scale and data.

---

## 3. Core Domain Model

### 3.1 Entity Relationship Overview

```
Organization (optional, enterprise)
  └── Server
        ├── Channel
        │     ├── Thread
        │     │     ├── Message
        │     │     └── ThreadSummary
        │     └── Message (top-level)
        ├── Role
        ├── Member (User ↔ Server join)
        ├── Agent
        ├── KnowledgeBaseEntry
        ├── ModerationCase
        └── ServerSettings
              ├── AIConfig
              ├── RetentionPolicy
              └── PrivacySettings

User (global)
  ├── Membership[] (servers joined)
  ├── NotificationProfile
  ├── PersonalAgent[]
  └── PrivacyPreferences
```

### 3.2 Key Entities

#### Message

```
Message {
  id:             UUID (snowflake-style, time-sortable)
  server_id:      UUID
  channel_id:     UUID
  thread_id:      UUID | null
  author_id:      UUID            // User or Agent
  author_type:    enum(user, agent, system)
  content:        text
  content_type:   enum(text, rich, embed, system)
  attachments:    Attachment[]
  reactions:      Reaction[]
  mentions:       UUID[]
  reply_to:       UUID | null
  embedding:      vector(float[]) // populated async by AI pipeline
  moderation:     ModerationResult | null
  is_deleted:     boolean
  is_edited:      boolean
  created_at:     timestamp
  edited_at:      timestamp | null
}
```

#### Server

```
Server {
  id:             UUID
  name:           string (2-100 chars)
  description:    text (max 1000 chars)
  owner_id:       UUID
  icon:           URL | null
  member_count:   integer (denormalized)
  channels:       Channel[]
  roles:          Role[]
  agents:         Agent[]
  ai_config: {
    summarization_enabled:   boolean (default: true)
    moderation_enabled:      boolean (default: true)
    knowledge_base_enabled:  boolean (default: true)
    search_enabled:          boolean (default: true)
    digest_enabled:          boolean (default: true)
  }
  retention_policy: RetentionPolicy
  privacy_settings: PrivacySettings
  created_at:     timestamp
}
```

#### Channel

```
Channel {
  id:             UUID
  server_id:      UUID
  name:           string (1-100 chars)
  type:           enum(text, voice, announcement, stage)
  topic:          text | null
  position:       integer
  category_id:    UUID | null
  permission_overrides: PermissionOverride[]
  ai_config_override:  Partial<AIConfig> | null  // per-channel overrides
  slowmode_seconds:    integer (default: 0)
  nsfw:           boolean
  created_at:     timestamp
}
```

#### Thread

```
Thread {
  id:             UUID
  channel_id:     UUID
  server_id:      UUID
  starter_message_id: UUID
  name:           string
  message_count:  integer (denormalized)
  participant_ids: UUID[]
  is_archived:    boolean
  is_locked:      boolean
  summary:        ThreadSummary | null
  created_at:     timestamp
  last_activity:  timestamp
}
```

#### Agent

```
Agent {
  id:             UUID
  server_id:      UUID | null      // null = personal agent
  owner_id:       UUID             // creator
  name:           string (2-50 chars)
  avatar:         URL | null
  role_description: text (max 2000 chars)
  personality: {
    tone:         enum(professional, friendly, casual, terse)
    formality:    float (0.0 - 1.0)
    verbosity:    float (0.0 - 1.0)
  }
  knowledge_scope: {
    channel_ids:   UUID[]
    kb_categories: string[]
    external_sources: ExternalSource[]
  }
  permissions: {
    can_post:       boolean
    can_react:      boolean
    can_pin:        boolean
    can_moderate:   boolean
    can_access_voice: boolean
  }
  constraints:    string[]         // behavioral rules as natural language
  assigned_channels: UUID[]
  model_backend:  enum(default, custom)
  custom_model_config: ModelConfig | null  // Phase 3
  status:         enum(active, paused, suspended, review)
  safety_review:  SafetyReviewResult
  created_at:     timestamp
  updated_at:     timestamp
}
```

#### KnowledgeBaseEntry

```
KnowledgeBaseEntry {
  id:             UUID
  server_id:      UUID
  title:          string
  content:        text
  category:       string
  tags:           string[]
  source_message_ids: UUID[]
  source_channel_ids: UUID[]
  embedding:      vector(float[])
  status:         enum(draft, published, deprecated)
  promoted_by:    UUID | null      // admin who promoted to official
  confidence:     float (0.0 - 1.0)
  view_count:     integer
  citation_count: integer          // times cited in AI answers
  created_at:     timestamp
  updated_at:     timestamp
  deprecated_at:  timestamp | null
}
```

#### ModerationCase

```
ModerationCase {
  id:             UUID
  server_id:      UUID
  channel_id:     UUID
  message_id:     UUID
  target_user_id: UUID
  tier:           enum(auto_resolve, flag_hold, observe)
  violation_type: string
  confidence:     float (0.0 - 1.0)
  explanation:    text             // AI-generated human-readable
  context_message_ids: UUID[]     // surrounding messages for context
  status:         enum(pending, approved, rejected, appealed, resolved)
  resolved_by:    UUID | null      // moderator
  resolution:     enum(remove, approve, edit, warn, ban, timeout) | null
  feedback_correct: boolean | null // was the AI's assessment right?
  created_at:     timestamp
  resolved_at:    timestamp | null
}
```

---

## 4. Service Decomposition

### 4.1 Service Registry

| Service | Responsibility | Owns Data | Depends On |
|---------|---------------|-----------|------------|
| **Gateway** | Auth, rate limiting, routing, WebSocket management | Session cache | Identity |
| **Messaging** | Message CRUD, threading, reactions, presence, delivery | Messages, Threads, Channels | Gateway, Event Bus |
| **Identity** | Users, authentication, OAuth, sessions | Users, Credentials | — |
| **Server Management** | Server CRUD, roles, permissions, member management | Servers, Roles, Members | Identity |
| **AI Pipeline** | Inference orchestration, model routing, embedding generation | Embeddings, inference cache | Model providers |
| **Summarization** | Thread summary generation, topic segmentation | ThreadSummaries | AI Pipeline, Messaging |
| **Search** | Semantic search, intent parsing, result synthesis | Search index, vector index | AI Pipeline, Knowledge Base |
| **Knowledge Base** | Entry extraction, curation, retrieval | KB entries | AI Pipeline, Messaging |
| **Moderation** | Content analysis, tiered enforcement, norm calibration | ModerationCases, NormModels | AI Pipeline, Messaging |
| **Agent** | Agent lifecycle, execution, sandbox, permission enforcement | Agents, AgentLogs | AI Pipeline, Messaging |
| **Notification** | Digest generation, relevance scoring, delivery | NotificationProfiles, Digests | AI Pipeline, Messaging |
| **Voice** | WebRTC signaling, media routing, transcription | VoiceSessions, Transcripts | AI Pipeline, Media |
| **Media** | File upload, processing, CDN integration, virus scanning | Attachments, files | Object storage |
| **Webhook/Events** | External event delivery, developer API subscriptions | Subscriptions, delivery logs | Event Bus |

### 4.2 Service Communication Contracts

Services communicate exclusively through:
1. **Synchronous RPC** — for request-response queries where the caller needs an immediate result (e.g., permission check during message send).
2. **Asynchronous events** — for notifications, triggers, and data propagation (e.g., `message.created` triggers summarization check, moderation scan, embedding generation, and search indexing in parallel).

No service directly accesses another service's database. Data is shared through APIs or events.

### 4.3 Critical Event Types

```
message.created        { server_id, channel_id, thread_id, message_id, author_type }
message.updated        { server_id, message_id, changes[] }
message.deleted        { server_id, message_id, deleted_by }
thread.created         { server_id, channel_id, thread_id }
thread.activity        { server_id, thread_id, message_count, participant_count }
member.joined          { server_id, user_id }
member.left            { server_id, user_id }
moderation.flagged     { server_id, case_id, tier, confidence }
moderation.resolved    { server_id, case_id, resolution, resolved_by }
kb.entry.created       { server_id, entry_id, source_message_ids }
kb.entry.updated       { server_id, entry_id, updated_by }
agent.invoked          { server_id, agent_id, channel_id, trigger }
voice.session.started  { server_id, channel_id, session_id }
voice.session.ended    { server_id, session_id, duration, participant_ids }
search.query           { server_id, user_id, query_text, result_count }
digest.generated       { user_id, server_ids[], item_count }
```

---

## 5. Messaging Engine

### 5.1 Requirements

| Requirement | Target |
|------------|--------|
| Message delivery latency (sender → recipient) | < 100ms (p95), < 200ms (p99) |
| Message ordering | Causal ordering per channel, total order per thread |
| Delivery guarantee | At-least-once with client-side deduplication |
| Max message size | 4,000 characters (text), 25MB per attachment |
| Concurrent connections per server | Up to 50,000 |
| Presence updates | < 500ms propagation |

### 5.2 Connection Management

Clients establish a persistent WebSocket connection to the Gateway. Each connection is authenticated and associated with a user session. The Gateway maintains a connection registry mapping `user_id → connection_id(s)` (users may have multiple active clients).

**Connection lifecycle:**
1. Client opens WSS connection with auth token.
2. Gateway validates token, registers connection, sends `READY` event with initial state (servers, channels, unread counts, presence).
3. Client subscribes to guilds/channels it is currently viewing.
4. Server pushes events (`MESSAGE_CREATE`, `TYPING_START`, `PRESENCE_UPDATE`, etc.) to subscribed connections.
5. Client sends heartbeats every 30 seconds; missed heartbeats trigger reconnect flow.

### 5.3 Message Flow

```
Client → Gateway (WSS)
  → Messaging Service
    → Validate permissions
    → Persist to primary DB
    → Publish message.created to Event Bus
    → Return acknowledgment to Gateway
Gateway → Fan-out to subscribed clients (WSS)

Event Bus → (parallel consumers)
  → AI Pipeline: generate embedding (async)
  → Moderation Service: scan content (async, blocks delivery if Tier 2)
  → Summarization Service: check thread thresholds
  → Search Service: index message
  → Notification Service: evaluate relevance
```

### 5.4 Moderation Hold Flow

For channels with Tier 2 moderation enabled, the message flow includes a hold step:

1. Message arrives at Messaging Service.
2. Messaging Service publishes `message.pending_moderation` event.
3. Moderation Service evaluates within 2-second SLA.
4. If **cleared** (confidence < flag threshold): `moderation.cleared` → message delivered normally.
5. If **flagged** (confidence > flag threshold): `moderation.flagged` → message held, author sees "message under review" indicator, moderators see it in dashboard.
6. If moderation service **times out** (> 2 seconds): message is delivered with a background moderation check. If flagged retroactively, it is removed and the moderator is notified.

### 5.5 Presence System

Presence is tracked per user per server with three sources of truth:
- **Client heartbeat** — active/idle/offline based on heartbeat and focus state.
- **Voice state** — in-voice status from the Voice Service.
- **Typing state** — ephemeral, 8-second TTL, broadcast only to the active channel.

Presence updates propagate to other members via the Gateway's subscription model. For servers with > 10,000 members, presence is only sent for the user's friends list and the members currently visible in the channel member sidebar.

---

## 6. AI Inference Pipeline

### 6.1 Architecture

The AI Pipeline is the central orchestration layer that all AI-dependent services route through. It abstracts model selection, manages inference capacity, and enforces cost controls.

```
┌─────────────────────────────────────────────┐
│              AI Pipeline Service             │
│                                             │
│  ┌─────────┐  ┌──────────┐  ┌───────────┐  │
│  │ Request  │  │  Model   │  │   Cost    │  │
│  │ Router   │→ │ Registry │→ │ Governor  │  │
│  └────┬────┘  └──────────┘  └───────────┘  │
│       │                                     │
│  ┌────▼────────────────────────────────┐    │
│  │        Inference Queue              │    │
│  │  Priority: real-time > near-RT > bg │    │
│  └────┬───────────┬───────────┬───────┘    │
│       ▼           ▼           ▼            │
│  ┌─────────┐ ┌─────────┐ ┌──────────┐     │
│  │ Model A │ │ Model B │ │ Model C  │     │
│  │ (fast)  │ │ (medium)│ │ (capable)│     │
│  └─────────┘ └─────────┘ └──────────┘     │
└─────────────────────────────────────────────┘
```

### 6.2 Request Classification

Every AI request is tagged with a latency tier and routed accordingly:

| Tier | Max Latency | Use Cases | Model Selection | Failure Mode |
|------|------------|-----------|----------------|-------------|
| **Real-time** | 500ms | KB lookup, redundancy detection, auto-complete | Smallest capable model, cached embeddings | Silent fallback (feature hidden) |
| **Near-real-time** | 5s | Moderation, thread summary, search synthesis | Mid-tier model, batched where possible | "Processing..." indicator → timeout message |
| **Background** | 5min | KB indexing, digest generation, re-summarization | Largest/most capable model | Retry with backoff, skip on repeated failure |

### 6.3 Embedding Generation

Every message is embedded asynchronously on creation:
1. `message.created` event triggers embedding worker.
2. Worker generates a vector embedding of the message content using the configured embedding model.
3. Embedding is stored alongside the message and indexed in the vector store.
4. Embedding is used by: semantic search, redundancy detection, knowledge base extraction, and moderation context analysis.

**Batch optimization:** During low-traffic periods, the pipeline batches recent unembedded messages (e.g., from burst traffic that overwhelmed real-time embedding) and processes them in bulk.

### 6.4 Cost Controls

- **Per-server inference budget:** Each server has a daily inference token budget based on tier (free, paid, enterprise). When budget is exhausted, background tasks are deferred and near-real-time features switch to cached/smaller models.
- **Token tracking:** Every inference request logs input tokens, output tokens, model used, and latency. These metrics feed into per-server and platform-wide dashboards.
- **Cache-first policy:** Before invoking a model, every request checks the inference cache. Identical or semantically similar queries (cosine similarity > 0.95) return cached results.

---

## 7. Thread Summarization

### 7.1 Trigger Conditions

The Summarization Service evaluates threads for summary generation when:
- Thread message count crosses 20 (configurable per server).
- No new messages in thread for 10 minutes (conversation conclusion heuristic).
- User explicitly requests a summary (`@AI summarize`).
- Thread message count crosses 50-message increments (rolling update for long threads).

### 7.2 Summary Structure

```
ThreadSummary {
  id:             UUID
  thread_id:      UUID
  server_id:      UUID
  version:        integer          // increments on re-summarization
  content: {
    question:     string | null    // what was asked / discussed
    options:      string[] | null  // alternatives considered
    conclusion:   string | null    // what was decided
    action_items: ActionItem[]     // tasks with assignees
    key_points:   string[]         // 3-7 bullet points
  }
  source_message_range: {
    first_id:     UUID
    last_id:      UUID
    count:        integer
  }
  model_used:     string
  confidence:     float (0.0 - 1.0)
  feedback: {
    edits:        Edit[]           // user corrections
    flags:        Flag[]           // user reports of inaccuracy
  }
  created_at:     timestamp
  updated_at:     timestamp
}
```

### 7.3 Re-summarization

When new messages are added to a previously summarized thread, the system re-evaluates:
- If the new messages are minor (< 5, no new decisions), the existing summary stands.
- If the new messages change the conclusion, add action items, or introduce new options, the summary is regenerated with the full thread context and the version is incremented.
- Previous summary versions are retained for audit purposes.

### 7.4 Topic Segmentation

For threads exceeding 50 messages:
1. The AI clusters messages into topic segments using embedding similarity and conversational flow markers (topic shifts, new questions, time gaps > 30 minutes).
2. Each segment gets a one-line header label.
3. Segments are delivered to the client as collapsible sections with anchor links.

---

## 8. Semantic Search

### 8.1 Search Pipeline

```
User Query (natural language)
  → Query Understanding
    → Intent classification (factual, exploratory, temporal, intent-based)
    → Entity extraction (channels, users, dates, topics)
    → Permission scope resolution
  → Retrieval
    → Vector search (embedding similarity against message + KB embeddings)
    → Keyword fallback (BM25 for exact-match terms, names, identifiers)
    → Hybrid ranking (RRF or learned fusion of vector + keyword scores)
  → Re-ranking
    → Authority weighting (pinned > admin > regular member)
    → Recency decay (configurable half-life, default 30 days)
    → Source diversity (no single thread dominates results)
  → Synthesis
    → For factual queries: compose a direct answer with inline citations
    → For exploratory queries: generate a thematic summary with thread links
    → For temporal queries: timeline of relevant events
  → Response
    → Synthesized answer + source citations + "show raw results" toggle
```

### 8.2 Index Structure

Two parallel indices maintained per server:

**Vector index:** Embeddings for every message and knowledge base entry. Supports approximate nearest neighbor (ANN) search with metadata filtering (channel_id, author_id, date range, author_type).

**Keyword index:** Full-text inverted index over message content. Supports exact phrase matching, wildcard, and boolean operators. Used as a fallback and for hybrid fusion.

### 8.3 Permission Enforcement

Search results are filtered at query time:
1. Resolve the user's accessible channel set from the permission system.
2. Apply channel filter to both vector and keyword queries.
3. Post-retrieval, re-validate each result's channel permission (defense in depth against stale permission caches).

No search result from a channel the user cannot access is ever returned — not in results, not in synthesized answers, not in citation counts.

### 8.4 Performance Targets

| Metric | Target |
|--------|--------|
| Query-to-first-result | < 2 seconds (p95) |
| Query-to-synthesized-answer | < 5 seconds (p95) |
| Index lag (message → searchable) | < 30 seconds |
| Max results per query | 50 raw, 1 synthesized |

---

## 9. Knowledge Base

### 9.1 Extraction Pipeline

```
message.created event
  → Knowledge Extraction Worker
    → Classify message: knowledge-bearing? (decision, fact, how-to, FAQ)
    → If yes:
      → Extract structured entry (title, content, category, tags)
      → Check for duplicates (embedding similarity > 0.90 against existing entries)
      → If duplicate: merge context, update source links
      → If new: create draft entry with confidence score
      → Link to source message(s)
    → Publish kb.entry.created event
```

### 9.2 Entry Lifecycle

```
[Message Extracted] → Draft → Published → Deprecated
                        ↓         ↓
                     Rejected   Updated (new version)
```

- **Draft:** AI-created, visible in KB but marked as unverified. Included in AI retrieval with lower authority weight.
- **Published:** Admin-promoted or auto-promoted (confidence > 0.9, cited 5+ times with no negative feedback). Full authority weight in retrieval.
- **Deprecated:** Marked outdated by admin or AI (detected contradiction with newer entries). Excluded from retrieval, visible in KB archive.

### 9.3 Cold-Start Bootstrap

For new servers with < 30 days of history:

1. **Documentation import:** Admin uploads Markdown files, connects a GitHub repo, or links Notion/Confluence pages. Content is parsed, chunked, embedded, and added as published KB entries with an "imported" source tag.
2. **Accelerated extraction:** For the first 30 days, the extraction threshold is lowered (confidence > 0.5 instead of > 0.7) and entries are surfaced more aggressively to build volume.
3. **Template knowledge bases:** Pre-populated KB templates for common server types ("Open-Source Project", "Gaming Community", "Remote Team") provide starter entries covering typical FAQ topics.

### 9.4 Deletion Propagation

When a user deletes a message that is a source for a KB entry:
1. The KB entry is flagged for review.
2. If the entry has other source messages, the deleted source is removed and the entry is re-evaluated.
3. If the entry has no remaining sources, it is moved to deprecated status.
4. The entry content is regenerated excluding the deleted message's content.

---

## 10. Moderation System

### 10.1 Processing Pipeline

```
message.created event
  → Moderation Worker
    → Content analysis (text classification, toxicity scoring)
    → Context analysis (surrounding 10 messages, author history in server)
    → Community norm lookup (server-specific calibration model)
    → Tier assignment:
      → confidence > 0.95 AND violation is clear-cut → Tier 1 (auto-resolve)
      → confidence 0.50 - 0.95 → Tier 2 (flag-and-hold)
      → confidence < 0.50 AND pattern-based concern → Tier 3 (observe)
      → confidence < 0.50 AND no pattern concern → Pass (no action)
    → Execute tier action
    → Create ModerationCase record
    → Publish moderation.flagged or moderation.resolved event
```

### 10.2 Tier 1 — Auto-Resolve

- Message is removed from delivery.
- Audit log entry created with: original content (encrypted), violation type, confidence, model used.
- Author receives a notification: "Your message was removed for [violation type]. You can appeal this decision."
- Appeal routes the case to Tier 2 for human review.
- Time budget: < 500ms from message receipt.

### 10.3 Tier 2 — Flag-and-Hold

- Message is withheld from channel delivery.
- Author sees: "Your message is being reviewed by a moderator."
- ModerationCase created with `status: pending`.
- Moderator dashboard displays:
  - The flagged message.
  - 10 surrounding messages (context window).
  - AI confidence score and human-readable explanation.
  - Author's moderation history in this server.
  - One-click actions: Approve, Remove, Edit, Warn, Timeout, Ban.
- Moderator decision updates the case and feeds back into the norm model.
- SLA target: 90% of Tier 2 cases resolved within 15 minutes during active moderation hours.

### 10.4 Tier 3 — Observe-and-Learn

- No action taken on any individual message.
- The system aggregates behavioral signals over time:
  - Escalating hostility score between specific user pairs.
  - New accounts matching behavioral fingerprints of previously banned users.
  - Channel-level sentiment drift (moving average over 24 hours).
- When a pattern reaches alert threshold, a private notification is sent to the moderation team with:
  - Summary of the observed pattern.
  - Relevant message links.
  - Suggested actions (not mandatory).

### 10.5 Community Norm Calibration

Each server maintains a norm model — a calibration layer that adjusts the base moderation model's thresholds based on that community's moderation history.

**Inputs:**
- Every Tier 2 moderator decision (approve/reject + feedback on whether the AI was correct).
- Server-level settings (strictness slider: 1-5, content categories enabled/disabled).
- Appeal outcomes.

**Update frequency:** Norm model recalibrated nightly using accumulated feedback. Changes are logged and reversible.

**Guardrails:** Norm calibration can adjust thresholds for context-dependent content (slang, sarcasm, heated debate) but **cannot** lower thresholds for platform-universal violations (CSAM, credible violence threats, doxxing, phishing). These are enforced at the platform level regardless of server settings.

---

## 11. AI Agents Framework

### 11.1 Agent Runtime

Each agent runs in a sandboxed execution environment:

```
Agent Invocation
  → Permission check (is agent active? is this channel assigned?)
  → Context assembly:
    → Channel messages (within agent's scope)
    → Knowledge base entries (within agent's KB scope)
    → Agent's conversation memory (last N interactions)
  → Prompt construction:
    → System prompt (role description + personality + constraints)
    → Context window (assembled above)
    → User input (triggering message or command)
  → AI Pipeline inference request
  → Safety filter (output screened for constraint violations)
  → Response delivery (posted to channel as agent identity)
  → Log execution (agent_id, trigger, tokens used, latency)
```

### 11.2 Agent Triggers

| Trigger Type | Description | Example |
|-------------|-------------|---------|
| **Mention** | User @mentions the agent | `@CodeReviewer check this function` |
| **Keyword** | Message contains configured keywords | Agent watches for "help" or "how do I" |
| **Event** | Server event fires | `member.joined` triggers Welcome Guide |
| **Schedule** | Cron-based invocation | Standup Bot runs daily at 9 AM per time zone |
| **Content pattern** | Message matches content pattern | Code block detected → Code Reviewer activates |
| **Manual** | Admin or user explicitly invokes | Slash command `/agent run DocBot` |

### 11.3 Agent Permissions Model

Agents inherit the intersection of their configured permissions and the channel's permission set. An agent cannot:
- Post in a channel it is not assigned to.
- Read messages from channels outside its knowledge scope.
- Moderate content unless explicitly granted `can_moderate`.
- Access another user's personal agent or DMs.
- Bypass the platform's content safety filters.

### 11.4 Safety Review

All agents pass through a safety review pipeline before activation:

1. **Automated scan:** Agent configuration is analyzed for red flags — role descriptions containing manipulation patterns, constraints that contradict platform policies, knowledge scopes that exceed reasonable boundaries.
2. **Constraint validation:** Behavioral constraints are parsed and validated against the platform's safety policy. Conflicting constraints are flagged.
3. **Output monitoring:** For the first 100 interactions, agent outputs are sampled at a higher rate (25% vs. normal 5%) and evaluated for policy compliance.
4. **Community reporting:** Users can report agent behavior, triggering a review cycle.

---

## 12. Notification & Digest Engine

### 12.1 Notification Classification

For every `message.created` event, the Notification Service evaluates each potential recipient:

```
For each (user who has access to the channel):
  → Is user the author? Skip.
  → Direct mention or reply? → Tier 1 (immediate alert)
  → Matches user's high-priority keywords? → Tier 1
  → From a starred contact? → Tier 1
  → Relevance score > user's threshold? → Tier 2 (include in next digest)
  → Otherwise → Tier 3 (silence)
```

### 12.2 Relevance Scoring Model

Each user has a `NotificationProfile` built from:

| Signal | Weight | Source |
|--------|--------|--------|
| Channel engagement frequency | High | Read/send history |
| Topic overlap with past interactions | Medium | Embedding similarity |
| Author relationship (conversations, replies) | Medium | Interaction graph |
| Message type (decision, question, blocker, casual) | Medium | AI classification |
| Time since last digest | Low | Schedule |
| Explicit feedback ("relevant" / "not relevant") | High | User input |

Relevance threshold starts at 0.5 and calibrates per user as feedback accumulates.

### 12.3 Digest Generation

Triggered per user at their configured interval (default: daily on first login).

```
For each server the user belongs to:
  → Collect messages since last digest
  → Filter to channels user has access to
  → Score each message against user's NotificationProfile
  → Cluster high-scoring messages by topic
  → For each cluster:
    → Generate one-line summary
    → Identify: decisions, blockers, pending-for-user, notable discussions
    → Attach source links
  → Rank clusters by relevance
  → Truncate to top 15 items (configurable)
  → Assemble structured digest
```

### 12.4 Digest Interaction

Users can query their digest:
- "Did anyone mention the deployment?" → Filtered search within digest scope.
- "Show me only blockers" → Category filter.
- "Mark all as caught up" → Clears unread state for digested channels.

---

## 13. Voice & Multimodal

### 13.1 Voice Architecture

```
Client A ←→ Media Server ←→ Client B
                ↓
         Voice Service
           ↓         ↓
   Transcription   Session
     Worker        Manager
        ↓              ↓
   AI Pipeline    Transcript DB
        ↓
   Meeting Notes
     Worker
```

### 13.2 Transcription Pipeline

1. Audio frames from each participant are sent to the media server.
2. Media server routes audio streams to the Transcription Worker.
3. Transcription Worker runs speech-to-text with speaker diarization.
4. Transcript segments are emitted as events: `{ speaker_id, text, timestamp, confidence }`.
5. Segments are persisted to Transcript DB and broadcast to voice channel participants as a live text feed.
6. Target latency: < 2 seconds from speech to displayed transcript.
7. Target accuracy: > 95% word error rate for English; > 90% for supported languages.

### 13.3 Meeting Notes Generation

Triggered on `voice.session.ended`:
1. Retrieve full transcript for the session.
2. Generate structured notes via AI Pipeline (background tier):
   - Attendees and duration.
   - Key topics with timestamps.
   - Decisions made.
   - Action items with assigned owners (identified from transcript references).
   - Open questions.
3. Post notes to the associated text channel as a system message with agent label.
4. Add relevant content to the knowledge base extraction pipeline.

### 13.4 Voice Connection Signaling

Connection establishment uses a standard WebRTC negotiation flow:
1. Client requests voice connection via REST API.
2. Voice Service returns signaling server endpoint and session token.
3. Client establishes WebRTC peer connection through the signaling server.
4. Media flows through the media server (SFU topology for groups, P2P for 1:1).
5. Disconnect is handled through heartbeat timeout or explicit leave.

---

## 14. Developer & Integration Platform

### 14.1 Event Subscription API

Developers register webhook endpoints or establish WebSocket connections to receive events:

```
POST /api/v1/webhooks
{
  "url": "https://example.com/hook",
  "events": ["message.created", "member.joined"],
  "server_id": "...",
  "secret": "..." // for HMAC signature verification
}
```

Events are delivered with:
- HMAC-SHA256 signature header for payload verification.
- Retry logic: 3 attempts with exponential backoff (1s, 5s, 30s).
- Dead letter queue after 3 failures; webhook disabled after 24 hours of consecutive failures.

### 14.2 Agent SDK Interface

```
// Pseudo-code: Agent SDK contract

interface AgentHandler {
  // Called when the agent is triggered
  onInvoke(context: AgentContext): Promise<AgentResponse>

  // Called when the agent's configuration changes
  onConfigUpdate(config: AgentConfig): void

  // Called on agent shutdown
  onDeactivate(): void
}

interface AgentContext {
  trigger:       TriggerEvent
  messages:      Message[]        // channel context within scope
  knowledgeBase: KBQueryInterface // scoped KB access
  memory:        MemoryStore      // persistent agent memory
  user:          User             // invoking user
  channel:       Channel
  server:        Server
}

interface AgentResponse {
  content:     string             // message content to post
  embeds?:     Embed[]            // rich embeds
  reactions?:  string[]           // reactions to add
  actions?:    Action[]           // pin, moderate, etc.
  private?:    boolean            // visible only to invoking user
}
```

### 14.3 Rate Limits

| Scope | Limit |
|-------|-------|
| API requests per app per minute | 600 |
| Webhook events per endpoint per minute | 1,000 |
| Agent responses per server per minute | 60 |
| AI inference requests per app per minute | 30 |

Rate limits are enforced per application, not per user. Enterprise tier multiplies all limits by 5x.

### 14.4 Workflow Automation Schema

```
Workflow {
  id:           UUID
  server_id:    UUID
  name:         string
  trigger: {
    event:      string           // e.g., "message.created"
    filter:     Expression       // e.g., channel_id == "..." AND content CONTAINS "?"
  }
  steps: [
    {
      type:     enum(ai_query, kb_search, send_message, invoke_agent, http_request, condition)
      config:   StepConfig
    }
  ]
  enabled:      boolean
  created_by:   UUID
  execution_log: ExecutionLog[]
}
```

---

## 15. Authentication, Authorization & Permissions

### 15.1 Authentication

- **Primary:** Email + password with mandatory password hashing (bcrypt, cost factor 12+).
- **OAuth:** Google, GitHub, Apple as federated identity providers.
- **MFA:** TOTP-based two-factor authentication, required for server owners and admins.
- **Enterprise SSO:** SAML 2.0 and OIDC for enterprise organizations (Phase 3).
- **Sessions:** JWT access tokens (15-minute TTL) + opaque refresh tokens (30-day TTL, rotated on use).
- **Bot/App tokens:** Long-lived tokens with configurable scopes, tied to an application registration.

### 15.2 Permission Model

Permissions use a layered override system:

```
Effective permission = Server defaults
  → overridden by Role permissions (highest role wins)
  → overridden by Channel permission overrides (per role or per user)
  → intersected with Agent permissions (for agent actions)
```

### 15.3 Permission Flags

```
SEND_MESSAGES          VIEW_CHANNEL           MANAGE_CHANNEL
MANAGE_MESSAGES        EMBED_LINKS            ATTACH_FILES
ADD_REACTIONS          MENTION_EVERYONE        MANAGE_ROLES
KICK_MEMBERS           BAN_MEMBERS            MANAGE_SERVER
CONNECT_VOICE          SPEAK                  MUTE_MEMBERS
DEAFEN_MEMBERS         MOVE_MEMBERS           MANAGE_AGENTS
CREATE_AGENTS          VIEW_MODERATION        MANAGE_MODERATION
VIEW_KNOWLEDGE_BASE    MANAGE_KNOWLEDGE_BASE  MANAGE_WEBHOOKS
ADMINISTRATOR          // grants all permissions
```

### 15.4 AI-Specific Permissions

In addition to standard permissions, AI features have granular controls:

| Permission | Scope | Default |
|-----------|-------|---------|
| `AI_SUMMARIES_ENABLED` | Per channel | On |
| `AI_MODERATION_ENABLED` | Per channel | On |
| `AI_SEARCH_ENABLED` | Per server | On |
| `AI_AGENTS_ALLOWED` | Per channel | On |
| `AI_KNOWLEDGE_BASE_OPT_OUT` | Per user | Off |
| `AI_DIGEST_ENABLED` | Per user | On |

---

## 16. Data Storage & Retention

### 16.1 Storage Tiers

| Store | Purpose | Data Types |
|-------|---------|------------|
| **Primary relational DB** | Transactional data, entities, relationships | Users, Servers, Channels, Roles, Members, Permissions |
| **Document store** | High-write-volume semi-structured data | Messages, ModerationCases, AgentLogs, AuditLogs |
| **Vector store** | Embedding storage and ANN search | Message embeddings, KB entry embeddings |
| **Cache layer** | Hot data, session state, rate limit counters | Presence, permissions cache, inference cache, recent messages |
| **Object storage** | Binary files | Attachments, avatars, voice recordings |
| **Time-series DB** | Metrics, analytics | Server activity, AI usage, moderation stats |

### 16.2 Retention Defaults

| Data Type | Default Retention | Configurable |
|-----------|------------------|-------------|
| Messages | Indefinite | Yes (per server, min 30 days) |
| Message embeddings | Same as message | No |
| Thread summaries | 90 days (or indefinite if promoted to KB) | Yes |
| Knowledge base entries | Indefinite | Yes |
| Moderation cases | 1 year | No (compliance requirement) |
| Moderation audit logs | 2 years | No |
| Voice transcripts | 30 days | Yes (per server) |
| Meeting notes | 90 days (or indefinite if promoted to KB) | Yes |
| Notification profiles | Active while user exists | No |
| Agent execution logs | 30 days | Yes |
| User data (account) | Active until deletion request | No |

### 16.3 Deletion Cascade

When a user requests account deletion (GDPR Article 17):

1. User record is anonymized (display name → "Deleted User", avatar → null, email → hashed).
2. Message content is retained but author is anonymized.
3. DM content is fully deleted.
4. Knowledge base entries derived from user's messages are flagged for review.
5. Moderation cases involving the user are anonymized but retained (compliance).
6. Notification profile and personal agents are deleted.
7. Process completes within 30 days, with confirmation sent to the user's email.

---

## 17. Privacy & Compliance

### 17.1 Data Processing Boundaries

```
┌──────────────────────────────────────────────┐
│                SERVER BOUNDARY                │
│                                              │
│  Messages → AI Pipeline → Summaries          │
│  Messages → AI Pipeline → KB Entries          │
│  Messages → AI Pipeline → Moderation          │
│                                              │
│  ✗ No data crosses server boundaries         │
│  ✗ No data sent to external model training   │
│  ✗ No cross-server knowledge sharing          │
│    (unless admin opts in + users notified)    │
└──────────────────────────────────────────────┘
```

### 17.2 AI Transparency Requirements

All AI-generated content includes metadata:

```
AIContentMetadata {
  generated_by:    enum(summarizer, moderator, agent, search, digest)
  model_id:        string (anonymized model identifier)
  source_data: {
    message_count: integer
    channel_ids:   UUID[]
    date_range:    { from: timestamp, to: timestamp }
  }
  confidence:      float | null
  generated_at:    timestamp
}
```

This metadata is:
- Stored alongside every AI-generated artifact.
- Surfaced in the client UI as an expandable "About this AI content" panel.
- Included in data export packages.

### 17.3 Compliance Matrix

| Regulation | Requirement | Implementation |
|-----------|-------------|----------------|
| **GDPR Art. 15** | Right of access | Data export API: full JSON export of user data within 72 hours |
| **GDPR Art. 17** | Right to erasure | Deletion cascade (see 16.3), 30-day completion SLA |
| **GDPR Art. 20** | Data portability | Structured export (JSON) of messages, KB contributions, agent configs |
| **GDPR Art. 22** | Automated decision-making | Moderation auto-resolve includes human appeal path; no fully automated decisions with significant effect |
| **COPPA** | Parental consent for < 13 | Age gate at registration; servers with minors require parental consent flow |
| **SOC 2 Type II** | Security controls | Annual audit, encryption at rest and in transit, access logging |
| **EU AI Act** | Transparency for AI systems | AI content labeling, moderation system risk assessment, public transparency report |

### 17.4 Data Residency

Enterprise servers can specify data residency:
- All primary data (messages, attachments, embeddings) stored in the specified region.
- AI inference routed to model endpoints in the same region (or nearest compliant region).
- CDN caching respects residency boundaries.
- Compliance verified through automated region-check in the data layer.

---

## 18. Observability & Reliability

### 18.1 Service Level Objectives (SLOs)

| Service | Availability | Latency (p95) | Error Rate |
|---------|-------------|---------------|------------|
| Messaging (send/receive) | 99.95% | 100ms | < 0.01% |
| Gateway (WebSocket) | 99.95% | N/A (persistent) | < 0.1% reconnect rate/hr |
| Search | 99.9% | 5s | < 0.5% |
| Moderation | 99.9% | 2s (Tier 2 SLA) | < 0.1% |
| Voice | 99.9% | N/A (real-time) | < 1% call drop rate |
| AI Pipeline | 99.5% | Tier-dependent | < 2% (graceful degradation) |
| Digest generation | 99.0% | N/A (batch) | < 1% missed digests |

### 18.2 Monitoring Stack

- **Metrics:** Request rate, error rate, latency percentiles, saturation per service. AI-specific: tokens consumed, inference latency, cache hit rate, cost per request.
- **Logging:** Structured JSON logs from all services. Correlation ID propagated across service boundaries. PII-scrubbed before storage.
- **Tracing:** Distributed tracing across the full request lifecycle (client → gateway → service → AI pipeline → response).
- **Alerting:** SLO-based alerts (burn rate), capacity alerts (> 80% utilization), cost alerts (daily AI spend exceeds budget by > 20%).

### 18.3 Failure Modes & Recovery

| Failure | Impact | Recovery |
|---------|--------|----------|
| AI Pipeline down | No summaries, search degradation, moderation falls back to Tier 1 only | Messaging unaffected. Cached results served. Background queue retries on recovery. |
| Primary DB failover | Brief write unavailability (< 30s) | Automatic failover to read replica promoted to primary. |
| Vector store down | Search returns keyword-only results, no embeddings | Graceful degradation to BM25 search. Embeddings queued for indexing on recovery. |
| Media server failure | Voice channel disconnects | Automatic reconnection to healthy media server. Session state preserved. |
| Event bus partition | Delayed AI processing, notifications | Messages still delivered (synchronous path). Events queued and replayed on recovery. |

---

## 19. Security

### 19.1 Encryption

| Layer | Standard |
|-------|----------|
| In transit | TLS 1.3 for all client-server and service-to-service communication |
| At rest — primary DB | AES-256 encryption |
| At rest — object storage | AES-256 server-side encryption |
| At rest — moderation content | Additional application-layer encryption (flagged content is sensitive) |
| Secrets management | Centralized secrets manager; no secrets in code, config files, or environment variables |

### 19.2 Input Validation

All user input is validated at the Gateway level:
- Message content: max 4,000 characters, sanitized against XSS payloads.
- File uploads: type validation, virus scanning, max size enforcement (25MB).
- API parameters: schema validation against OpenAPI spec, reject unknown fields.
- Agent configuration: natural-language constraints parsed and validated against safety policy.
- Search queries: injection-safe query parsing, length limited to 500 characters.

### 19.3 Abuse Prevention

| Vector | Mitigation |
|--------|-----------|
| Spam/flood | Per-user, per-channel, and per-server rate limits. Slowmode per channel. |
| Account creation abuse | Email verification, CAPTCHA on registration, IP-based throttling |
| Raid detection | AI-based coordinated behavior detection (similar messages from new accounts in short window) |
| Agent prompt injection | Agent outputs filtered through safety layer. User inputs to agents are sandboxed — they cannot modify the agent's system prompt. |
| API abuse | Per-app rate limits, anomaly detection on request patterns, automatic suspension |
| Data scraping | Rate limits on message history API, no bulk export without admin authorization |

### 19.4 Audit Logging

All privileged actions generate immutable audit log entries:
- Moderation actions (AI and human).
- Permission changes.
- Agent creation, modification, suspension.
- Data deletion requests and execution.
- Admin setting changes.
- API key creation and revocation.

Audit logs are retained for 2 years minimum and are not modifiable or deletable by server admins.

---

## 20. Client Architecture

### 20.1 Platform Targets

| Platform | Technology | Priority |
|----------|-----------|----------|
| **Web** | Single-page application (SPA) | Phase 1 — primary |
| **Desktop** | Electron wrapper around web app | Phase 1 |
| **iOS** | React Native | Phase 1 |
| **Android** | React Native | Phase 1 |
| **CLI** | Terminal client for developer workflows | Phase 2 |

### 20.2 Client Responsibilities

- WebSocket connection management, heartbeat, reconnection with backoff.
- Local message cache for offline resilience and instant rendering.
- Optimistic UI updates (message appears immediately, confirmed async).
- Client-side deduplication of messages (at-least-once delivery model).
- Permission evaluation for UI element visibility (show/hide based on computed permissions).
- AI content rendering: distinct visual treatment for AI-generated messages, summaries, and labels.
- Digest UI: structured display with category filters, search within digest, and "mark as caught up."
- Accessibility: WCAG 2.1 AA compliance for all interactive elements.

### 20.3 Real-Time State Management

The client maintains a local state store synced via WebSocket events:

```
ClientState {
  user:           User
  servers:        Map<server_id, ServerState>
  activeServer:   server_id
  activeChannel:  channel_id
  connections:    ConnectionState     // WS status, voice status
  notifications:  NotificationState   // unread counts, digest state
}

ServerState {
  server:         Server
  channels:       Map<channel_id, ChannelState>
  members:        Map<user_id, MemberPresence>  // lazy-loaded
  roles:          Role[]
}

ChannelState {
  channel:        Channel
  messages:       Message[]           // windowed, max 200 in memory
  threads:        Map<thread_id, ThreadState>
  unreadCount:    integer
  lastReadId:     UUID
}
```

---

## 21. API Specification Overview

### 21.1 REST API Conventions

- **Base URL:** `https://api.aicord.com/v1`
- **Auth:** Bearer token in `Authorization` header.
- **Content-Type:** `application/json` for all request/response bodies.
- **Pagination:** Cursor-based using `before` and `after` parameters with `limit` (default 50, max 100).
- **Rate Limiting:** `X-RateLimit-Limit`, `X-RateLimit-Remaining`, `X-RateLimit-Reset` headers.
- **Errors:** Consistent error envelope:

```json
{
  "error": {
    "code": "PERMISSION_DENIED",
    "message": "You do not have permission to send messages in this channel.",
    "details": {}
  }
}
```

### 21.2 Core Endpoints

| Method | Path | Description |
|--------|------|-------------|
| **Messaging** | | |
| GET | `/channels/{id}/messages` | List messages (paginated) |
| POST | `/channels/{id}/messages` | Send a message |
| PATCH | `/messages/{id}` | Edit a message |
| DELETE | `/messages/{id}` | Delete a message |
| **Threads** | | |
| POST | `/channels/{id}/threads` | Create a thread |
| GET | `/threads/{id}/summary` | Get thread summary |
| POST | `/threads/{id}/summary/request` | Request summary generation |
| **Search** | | |
| POST | `/servers/{id}/search` | Semantic search |
| **Knowledge Base** | | |
| GET | `/servers/{id}/knowledge` | List KB entries (paginated, filterable) |
| GET | `/knowledge/{id}` | Get KB entry with sources |
| PATCH | `/knowledge/{id}` | Update KB entry (admin) |
| POST | `/knowledge/{id}/promote` | Promote to published (admin) |
| POST | `/knowledge/{id}/deprecate` | Mark as deprecated (admin) |
| **Moderation** | | |
| GET | `/servers/{id}/moderation/cases` | List moderation cases |
| POST | `/moderation/cases/{id}/resolve` | Resolve a case |
| POST | `/moderation/cases/{id}/appeal` | Appeal a decision |
| **Agents** | | |
| GET | `/servers/{id}/agents` | List agents |
| POST | `/servers/{id}/agents` | Create agent |
| PATCH | `/agents/{id}` | Update agent config |
| DELETE | `/agents/{id}` | Deactivate agent |
| **Notifications** | | |
| GET | `/users/@me/digest` | Get current digest |
| POST | `/users/@me/digest/query` | Query within digest |
| PATCH | `/users/@me/notifications/profile` | Update notification preferences |
| **Voice** | | |
| POST | `/channels/{id}/voice/join` | Request voice connection |
| GET | `/voice/sessions/{id}/transcript` | Get session transcript |
| GET | `/voice/sessions/{id}/notes` | Get meeting notes |

### 21.3 WebSocket Events (Gateway)

**Client → Server:**

| Event | Payload | Description |
|-------|---------|-------------|
| `IDENTIFY` | `{ token }` | Authenticate connection |
| `HEARTBEAT` | `{ seq }` | Keep-alive (every 30s) |
| `SUBSCRIBE` | `{ server_id, channel_ids }` | Subscribe to channel events |
| `UNSUBSCRIBE` | `{ channel_ids }` | Unsubscribe from channels |
| `TYPING_START` | `{ channel_id }` | Typing indicator |
| `VOICE_STATE_UPDATE` | `{ channel_id, self_mute, self_deaf }` | Voice state change |

**Server → Client:**

| Event | Payload | Description |
|-------|---------|-------------|
| `READY` | `{ user, servers[], session_id }` | Initial state on connect |
| `MESSAGE_CREATE` | `Message` | New message |
| `MESSAGE_UPDATE` | `Message` | Edited message |
| `MESSAGE_DELETE` | `{ id, channel_id }` | Deleted message |
| `THREAD_SUMMARY_UPDATE` | `ThreadSummary` | New/updated thread summary |
| `MODERATION_HOLD` | `{ message_id, status }` | Message held for review (author only) |
| `MODERATION_RELEASE` | `{ message_id, action }` | Held message released or removed |
| `PRESENCE_UPDATE` | `{ user_id, status }` | User presence change |
| `TYPING_START` | `{ user_id, channel_id }` | Someone is typing |
| `DIGEST_READY` | `{ digest_id, item_count }` | User's digest is available |
| `KB_ENTRY_CREATED` | `{ entry_id, title }` | New KB entry in server |
| `AGENT_RESPONSE` | `Message` | Agent posted a message |
| `VOICE_SESSION_NOTES` | `{ session_id, notes_message_id }` | Meeting notes posted |

---

## 22. Non-Functional Requirements

### 22.1 Performance

| Metric | Requirement |
|--------|-------------|
| Message send-to-receive latency | < 100ms (p95), < 200ms (p99) |
| API response time (non-AI) | < 200ms (p95) |
| Semantic search query | < 5s (p95) |
| Thread summary generation | < 10s |
| Page load (initial) | < 3s on 4G connection |
| WebSocket reconnect | < 2s with state recovery |

### 22.2 Scalability (Launch → Year 2)

| Dimension | Launch | Year 2 |
|-----------|--------|--------|
| Concurrent users | 100,000 | 1,000,000 |
| Messages per second | 50,000 | 500,000 |
| Concurrent AI inference requests | 1,000 | 10,000 |
| Servers | 10,000 | 100,000 |
| Messages stored | 1 billion | 50 billion |
| Vector embeddings | 1 billion | 50 billion |

### 22.3 Availability

- **Messaging core:** 99.95% uptime (< 26 minutes downtime/month).
- **AI features:** 99.5% uptime (< 3.6 hours downtime/month). Downtime does not affect messaging.
- **Planned maintenance:** Zero-downtime deployments via rolling updates.

### 22.4 Data Durability

- **Messages:** 99.999999999% (11 nines) durability through replicated storage.
- **Attachments:** Same durability via replicated object storage.
- **Backups:** Daily automated backups with 30-day retention. Point-in-time recovery capability.

### 22.5 Accessibility

- WCAG 2.1 AA compliance for all client applications.
- Screen reader support for message content, AI-generated summaries, and moderation indicators.
- Keyboard navigation for all interactive elements.
- Color contrast ratios meeting AA standards; AI content labels must be distinguishable without relying solely on color.

---

## 23. Phase 1 Scope & Milestones

### 23.1 Phase 1 Feature Set

| Feature | Included | Notes |
|---------|:--------:|-------|
| Real-time text messaging | Yes | Channels, threads, reactions, mentions, presence |
| Roles & permissions | Yes | Full permission model including AI-specific flags |
| Thread summarization | Yes | Auto + on-demand, structured format |
| Semantic search | Yes | Natural-language queries, synthesized answers |
| AI moderation (Tier 1 + 2) | Yes | Auto-resolve + flag-and-hold |
| AI moderation (Tier 3) | No | Phase 2 |
| Personalized digest | Yes | Daily, structured, role-ranked |
| Knowledge base | No | Phase 2 (schema designed, extraction pipeline stubbed) |
| Custom AI agents | No | Phase 2 (Agent model and runtime designed, not exposed) |
| Voice channels | No | Phase 2 (media infrastructure designed) |
| Developer API | No | Phase 3 (internal API designed to become public) |
| Workflow automation | No | Phase 3 |
| Agent marketplace | No | Phase 3 |
| Enterprise SSO | No | Phase 3 |
| Live voice translation | No | Phase 3 |
| Web client | Yes | Primary client |
| Desktop client | Yes | Electron wrapper |
| Mobile client | Yes | React Native (iOS + Android) |

### 23.2 Milestones

| Milestone | Target | Deliverable |
|-----------|--------|-------------|
| **M1: Core Messaging** | Month 2 | Servers, channels, threads, messages, roles, permissions. WebSocket real-time delivery. Web client MVP. |
| **M2: AI Foundation** | Month 3 | AI Pipeline operational. Embedding generation for all messages. Inference routing with tiered latency. |
| **M3: Summarization + Search** | Month 4 | Thread auto-summarization live. Semantic search returning synthesized answers. |
| **M4: Moderation** | Month 5 | Tier 1 + Tier 2 moderation operational. Moderator dashboard. Norm calibration seed. |
| **M5: Digest + Polish** | Month 5.5 | Daily digest generation. Notification relevance engine. Client UX polish. |
| **M6: Launch** | Month 6 | Public beta. All Phase 1 features stable. Monitoring, alerting, and incident response operational. |

### 23.3 Success Criteria

Phase 1 is considered successful when:
- 10,000+ active users across 100+ servers.
- AI summary engagement rate > 40%.
- Moderation false positive rate < 20%.
- Message delivery latency < 100ms (p95).
- AI Pipeline availability > 99%.
- Zero critical security incidents.

---

## 24. Glossary

| Term | Definition |
|------|-----------|
| **Agent** | A configurable AI entity with a defined role, personality, and permissions that operates within a server or for a specific user. |
| **ANN** | Approximate Nearest Neighbor — algorithm for fast similarity search in high-dimensional vector spaces. |
| **Channel** | A communication space within a server. Types: text, voice, announcement, stage. |
| **Digest** | A periodic, AI-generated summary of relevant activity across a user's subscribed channels. |
| **Embedding** | A fixed-length vector representation of text, used for semantic similarity comparisons. |
| **Event Bus** | The asynchronous message broker connecting services via pub/sub events. |
| **Gateway** | The edge service handling client WebSocket connections, authentication, and event routing. |
| **Knowledge Base (KB)** | A server's AI-curated, searchable repository of facts, decisions, and instructions extracted from conversation history. |
| **Moderation Case** | A record of an AI or human moderation decision, including context, confidence, and resolution. |
| **Norm Model** | A per-server calibration layer that adjusts moderation thresholds based on community-specific feedback. |
| **Presence** | A user's current status (online, idle, offline, in-voice) within a server. |
| **RRF** | Reciprocal Rank Fusion — a technique for combining ranked results from multiple retrieval methods. |
| **Server** | A community space containing channels, members, roles, agents, and configuration. Analogous to a Discord server or Slack workspace. |
| **SFU** | Selective Forwarding Unit — a media server topology that forwards audio/video streams without mixing, enabling scalable group calls. |
| **Thread** | A focused conversation branching from a channel message, with its own message history and optional summary. |
| **Tier (Moderation)** | One of three moderation response levels: Tier 1 (auto-resolve), Tier 2 (flag-and-hold), Tier 3 (observe-and-learn). |
| **Tier (AI Latency)** | One of three inference latency classes: real-time (< 500ms), near-real-time (< 5s), background (< 5min). |
| **Vector Store** | A database optimized for storing and querying high-dimensional vector embeddings. |
