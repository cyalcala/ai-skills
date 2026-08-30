---
name: ai-skills-registry
description: "Unified registry of 218 skills — machine-readable index with routing, categories, use-case profiles, and invocation reference. Auto-generated from skills/*/SKILL.md. Re-run: python scripts/generate-skill-registry.py"
metadata:
  version: 1.0.0
  generated: 2026-08-30T05:09:01Z
  skill_count: 218
  category_count: 11
  profile_count: 9
---

# AI Skills Registry (218 skills)

Machine-readable, agent-invokable, always regenerable.

```
Regenerate:  python scripts/generate-skill-registry.py
JSON export: python scripts/generate-skill-registry.py --json
Last built:  2026-08-30T05:09:01Z
```

## Quick Route

```
What are you doing?
│
├─ Don't know yet ────────────────→ interview-me
├─ Rough idea, need variants ─────→ idea-refine
├─ Need a spec ───────────────────→ spec-driven-development
├─ Have spec, need tasks ──────────→ planning-and-task-breakdown
├─ Implementing code ──────────────→ incremental-implementation
│   ├─ UI work ───────────────────→ frontend-ui-engineering
│   ├─ Full site/landing page ────→ web-design-os
│   ├─ API work ──────────────────→ api-and-interface-design
│   ├─ Need doc-verified code ────→ source-driven-development
│   └─ High stakes / unfamiliar ──→ doubt-driven-development
├─ Writing/running tests ──────────→ test-driven-development
├─ Something broke ────────────────→ systematic-debugging
├─ Reviewing code ─────────────────→ code-review-and-quality
│   ├─ Too complex ───────────────→ code-simplification
│   ├─ Security concerns ─────────→ security-and-hardening
│   └─ Performance concerns ──────→ performance-optimization
├─ Writing copy ───────────────────→ copywriting
│   ├─ Sales/direct response ─────→ direct-response-copy
│   ├─ Ad copy (Meta) ────────────→ ad-copy
│   ├─ Landing page bridge ───────→ landing-page-copy
│   └─ Copy review ───────────────→ copychief
├─ Marketing strategy ─────────────→ marketing-plan
│   ├─ Positioning ───────────────→ product-positioning
│   ├─ Launch plan ───────────────→ product-launch-gtm
│   └─ Competitor analysis ───────→ competitor-profiling
├─ Outreach / prospecting ─────────→ cold-email
├─ Diagrams ───────────────────────→ excalidraw-diagram-generator
│   ├─ UML ───────────────────────→ uml
│   ├─ Cloud architecture ────────→ cloud
│   └─ Knowledge graph ───────────→ graphify
├─ Committing / branching ─────────→ git-workflow-and-versioning
├─ CI/CD pipeline ─────────────────→ ci-cd-and-automation
├─ Deploying ──────────────────────→ shipping-and-launch
└─ Writing docs / ADRs ────────────→ documentation-and-adrs
```

## Use-Case Profiles

Curated starting routes. Setup installs every skill; profiles focus the router.

### agent-and-automation

`agent-governance-kernel`, `agents-sdk`, `claude-code-setup`, `using-agent-skills`, `using-superpowers`, `subagent-driven-development`, `dispatching-parallel-agents`, `task-observer`, `context-engineering`, `llm-council`, `graphify`, `find-skills`, `find-docs`, `ci-cd-and-automation`

### architecture-and-diagrams

`architecture`, `uml`, `archimate`, `bpmn`, `cloud`, `network`, `iot`, `data-analytics`, `graphviz`, `excalidraw-diagram-generator`, `canvas`, `mindmap`, `vega`, `infographic`, `infocard`

### cloud-and-platform

`cloud`, `cloudflare`, `wrangler`, `workers-best-practices`, `durable-objects`, `astro-developer`, `astro-pr-writer`, `supabase`, `supabase-postgres-best-practices`, `sandbox-sdk`, `agents-sdk`, `api-and-interface-design`, `ci-cd-and-automation`

### delivery-and-maintenance

`planning-and-task-breakdown`, `writing-plans`, `executing-plans`, `incremental-implementation`, `test-driven-development`, `verification-before-completion`, `requesting-code-review`, `receiving-code-review`, `finishing-a-development-branch`, `git-workflow-and-versioning`, `shipping-and-launch`, `analyze-github-action-logs`, `triage`, `debugging-and-error-recovery`, `systematic-debugging`, `deprecation-and-migration`

### documents-and-publishing

`writing-skills`, `documentation-and-adrs`, `source-driven-development`, `writing-plans`, `bpmn`, `vega`, `infographic`, `infocard`

### immersive-web

`web-design-os`, `experience-architect`, `creative-tech-selection`, `cinematic-storytelling`, `3d-web-experience`, `generative-interaction`, `ai-asset-pipeline`, `gsap-framer-scroll-animation`, `frontend-design`, `design-taste-frontend`, `accessibility`, `performance`, `web-perf`, `visual-qa`, `award-critique`, `browser-testing-with-devtools`

### product-ui

`frontend-ui-engineering`, `accessibility`, `shadcn`, `impeccable`, `performance-optimization`, `core-web-vitals`, `seo`, `web-quality-audit`, `browser-testing-with-devtools`, `security`, `api-and-interface-design`, `architecture`, `test-driven-development`

### quality-hardening

`visual-qa`, `award-critique`, `web-quality-audit`, `accessibility`, `performance`, `performance-optimization`, `core-web-vitals`, `web-perf`, `seo`, `best-practices`, `security`, `security-and-hardening`, `browser-testing-with-devtools`, `verification-before-completion`

### web-design

`web-design-os`, `experience-architect`, `frontend-design`, `frontend-ui-engineering`, `design-taste-frontend`, `accessibility`, `visual-qa`, `creative-tech-selection`, `cinematic-storytelling`, `award-critique`, `ai-asset-pipeline`, `3d-web-experience`, `generative-interaction`, `gsap-framer-scroll-animation`, `emil-design-eng`, `impeccable`, `shadcn`, `performance`, `performance-optimization`, `web-perf`, `core-web-vitals`, `seo`, `web-quality-audit`, `browser-testing-with-devtools`, `best-practices`

## Full Registry

### Process / Methodology (24)

| Skill | Slug | Ver | Description |
|-------|------|-----|-------------|
| using-agent-skills | `using-agent-skills` | - | Discovers and invokes agent skills. Use when starting a session or when you need to discover which skill applies to the ... |
| using-superpowers | `using-superpowers` | - | Use when starting any conversation - establishes how to find and use skills, requiring skill invocation before ANY respo... |
| brainstorming | `brainstorming` | - | You MUST use this before any creative work - creating features, building components, adding functionality, or modifying ... |
| writing-plans | `writing-plans` | - | Use when you have a spec or requirements for a multi-step task, before touching code |
| executing-plans | `executing-plans` | - | Use when you have a written implementation plan to execute in a separate session with review checkpoints |
| subagent-driven-development | `subagent-driven-development` | - | Use when executing implementation plans with independent tasks in the current session |
| dispatching-parallel-agents | `dispatching-parallel-agents` | - | Use when facing 2+ independent tasks that can be worked on without shared state or sequential dependencies |
| finishing-a-development-branch | `finishing-a-development-branch` | - | Use when implementation is complete, all tests pass, and you need to decide how to integrate the work - guides completio... |
| verification-before-completion | `verification-before-completion` | - | Use when about to claim work is complete, fixed, or passing, before committing or creating PRs - requires running verifi... |
| incremental-implementation | `incremental-implementation` | - | Delivers changes incrementally. Use when implementing any feature or change that touches more than one file. Use when yo... |
| spec-driven-development | `spec-driven-development` | - | Creates specs before coding. Use when starting a new project, feature, or significant change and no specification exists... |
| idea-refine | `idea-refine` | - | Refines ideas iteratively. Refine ideas through structured divergent and convergent thinking. Use "idea-refine" or "idea... |
| planning-and-task-breakdown | `planning-and-task-breakdown` | - | Breaks work into ordered tasks. Use when you have a spec or clear requirements and need to break work into implementable... |
| planning-with-files | `planning-with-files` | 3.10.0 | Manus-style persistent file-based planning: keeps task_plan.md, findings.md, and progress.md on disk so work survives co... |
| context-engineering | `context-engineering` | - | Optimizes agent context setup. Use when starting a new session, when agent output quality degrades, when switching betwe... |
| source-driven-development | `source-driven-development` | - | Grounds every implementation decision in official documentation. Use when you want authoritative, source-cited code free... |
| find-skills | `find-skills` | - | Helps users discover and install agent skills when they ask questions like "how do I do X", "find a skill for X", "is th... |
| ponytail | `ponytail` | - |  |
| karpathy-skills | `karpathy-skills` | 1.0.0 | Four coding discipline principles derived from Andrej Karpathy's observations on LLM coding pitfalls — think before codi... |
| caveman | `caveman` | 1.0.0 |  |
| go-mode | `go-mode` | 2.0.0 | Autonomous goal execution — give a goal, get a plan, confirm, execute, report. You steer, Claude drives. |
| vibe-coding | `vibe-coding` | 1.0.0 | Guides beginner-to-intermediate developers through web development, Claude Code skills creation, and AI-assisted coding ... |
| writing-skills | `writing-skills` | - | Use when creating new skills, editing existing skills, or verifying skills work before deployment |
| agent-governance-kernel | `agent-governance-kernel` | - | Portable governance protocol for autonomous work — verify current reality, resolve authority, bound one unit of work, ro... |

### Design / Frontend / UI (23)

| Skill | Slug | Ver | Description |
|-------|------|-----|-------------|
| web-design-os | `web-design-os` | - | Orchestrate an accessible, distinctive web-design pipeline from brief through strategy, implementation, performance, vis... |
| experience-architect | `experience-architect` | - | Turn a web brief into a coherent experience concept, user journey, narrative, design contract, and implementation plan. ... |
| frontend-design | `frontend-design` | - | Guidance for distinctive, intentional visual design when building new UI or reshaping an existing one. Helps with aesthe... |
| frontend-ui-engineering | `frontend-ui-engineering` | - | Builds production-quality UIs. Use when building or modifying user-facing interfaces. Use when creating components, impl... |
| design-taste-frontend | `taste-skill` | - | Anti-slop frontend skill for landing pages, portfolios, and redesigns. The agent reads the brief, infers the right desig... |
| impeccable | `impeccable` | - | Use when the user wants to design, redesign, shape, critique, audit, polish, clarify, distill, harden, optimize, adapt, ... |
| emil-design-eng | `emil-design-eng` | - | This skill encodes Emil Kowalski's philosophy on UI polish, component design, animation decisions, and the invisible det... |
| shadcn | `shadcn` | - | Manages shadcn components and projects — adding, searching, fixing, debugging, styling, and composing UI, including chat... |
| brand-guidelines | `brand-guidelines` | - | Applies Anthropic's official brand colors and typography to any sort of artifact that may benefit from having Anthropic'... |
| visual-qa | `visual-qa` | - | Run screenshot, DOM, functional, responsive, accessibility, and performance review loops for web interfaces. Use after i... |
| creative-tech-selection | `creative-tech-selection` | - | Choose the simplest reliable technology for visual effects, motion, interaction, 3D, video, audio, and generative graphi... |
| cinematic-storytelling | `cinematic-storytelling` | - | Design purposeful scroll narratives, motion hierarchy, and cinematic pacing for web experiences. Use for story-led landi... |
| ai-asset-pipeline | `ai-asset-pipeline` | - | Plan and integrate generated image, video, audio, and 3D assets without fabricating provider access or capabilities. Use... |
| 3d-web-experience | `3d-web-experience` | - | Build opt-in Three.js, React Three Fiber, shader, and 3D web experiences with progressive fallbacks, accessible controls... |
| generative-interaction | `generative-interaction` | - | Design restrained generative, physics, pointer, particle, and audio-reactive interactions with deterministic behavior an... |
| gsap-framer-scroll-animation | `gsap-framer-scroll-animation` | - |  |
| award-critique | `award-critique` | - | Critique web experiences against craft, originality, usability, motion, typography, content, accessibility, performance,... |
| ui-pro-max | `ui-pro-max` | 1.0.0 | UI/UX design intelligence for web, mobile, and desktop. Searchable local data: 79 styles, 192 product palettes, 74 font ... |
| remotion | `remotion` | 4.0.0 | Remotion video creation in React - dynamic concept catalog for video briefs, cold audience optimization, and technical b... |
| image | `image` | - | When the user wants to create, generate, edit, or optimize images for marketing — blog heroes, social graphics, product ... |
| video | `video` | - | When the user wants to create, generate, or produce video content using AI tools or programmatic frameworks. Also use wh... |
| ai-content-generation | `ai-content-generation` | - | When the user wants to create AI-generated image or video content: a faceless influencer or persona for TikTok and Insta... |
| social-card-gen | `social-card-gen` | - | Generate platform-specific social post variants (Twitter/X, LinkedIn, Reddit) from one source input. Works with or witho... |

### Quality / Performance / SEO / Accessibility (13)

| Skill | Slug | Ver | Description |
|-------|------|-----|-------------|
| accessibility | `accessibility` | - | Audit and improve web accessibility following WCAG 2.2 guidelines. Use when asked to "improve accessibility", "a11y audi... |
| performance | `performance` | - | Optimize web performance for faster loading and better user experience. Use when asked to "speed up my site", "optimize ... |
| performance-optimization | `performance-optimization` | - | Optimizes application performance. Use when performance requirements exist, when you suspect performance regressions, or... |
| core-web-vitals | `core-web-vitals` | - | Optimize Core Web Vitals (LCP, INP, CLS) for better page experience and search ranking. Use when asked to "improve Core ... |
| web-perf | `web-perf` | - | Analyzes web performance using Chrome DevTools MCP. Measures Core Web Vitals (LCP, INP, CLS) and supplementary metrics (... |
| seo | `seo` | - | Optimize for search engine visibility and ranking. Use when asked to "improve SEO", "optimize for search", "fix meta tag... |
| seo-audit | `seo-audit` | - | When the user wants to audit, review, or diagnose SEO issues on their site. Also use when the user mentions "SEO audit,"... |
| best-practices | `best-practices` | - | Apply modern web development best practices for security, compatibility, and code quality. Use when asked to "apply best... |
| web-quality-audit | `web-quality-audit` | - | Comprehensive web quality audit covering performance, accessibility, SEO, and best practices. Use when asked to "audit m... |
| browser-testing-with-devtools | `browser-testing-with-devtools` | - | Tests in real browsers. Use when building or debugging anything that runs in a browser. Use when you need to inspect the... |
| ai-seo | `ai-seo` | - | When the user wants to optimize content for AI search engines, get cited by LLMs, or appear in AI-generated answers. Als... |
| ai-discoverability-audit | `ai-discoverability-audit` | - | Audit how a brand appears in AI-powered search (ChatGPT, Perplexity, Claude, Gemini). Use when user mentions "AI search,... |
| schema | `schema` | - | When the user wants to add, fix, or optimize schema markup and structured data on their site. Also use when the user men... |

### Coding / Review / Debugging (14)

| Skill | Slug | Ver | Description |
|-------|------|-----|-------------|
| test-driven-development | `test-driven-development` | - | Use when implementing any feature or bugfix, before writing implementation code |
| code-review-and-quality | `code-review-and-quality` | - | Conducts multi-axis code review. Use before merging any change. Use when reviewing code written by yourself, another age... |
| code-simplification | `code-simplification` | - | Simplifies code for clarity. Use when refactoring code for clarity without changing behavior. Use when code works but is... |
| security-and-hardening | `security-and-hardening` | - | Hardens code against vulnerabilities. Use when handling user input, authentication, data storage, or external integratio... |
| requesting-code-review | `requesting-code-review` | - | Use when completing tasks, implementing major features, or before merging to verify work meets requirements |
| receiving-code-review | `receiving-code-review` | - | Use when receiving code review feedback, before implementing suggestions, especially if feedback seems unclear or techni... |
| debugging-and-error-recovery | `debugging-and-error-recovery` | - | Guides systematic root-cause debugging. Use when tests fail, builds break, behavior doesn't match expectations, or you e... |
| systematic-debugging | `systematic-debugging` | - | Use when encountering any bug, test failure, or unexpected behavior, before proposing fixes |
| triage | `triage` | - | Triage a bug report. Reproduces the bug, diagnoses the root cause, verifies whether the behavior is intentional, and att... |
| documentation-and-adrs | `documentation-and-adrs` | - | Records decisions and documentation. Use when making architectural decisions, changing public APIs, shipping features, o... |
| api-and-interface-design | `api-and-interface-design` | - | Guides stable API and interface design. Use when designing APIs, module boundaries, or any public interface. Use when cr... |
| analyze-github-action-logs | `analyze-github-action-logs` | - | Analyze recent GitHub Actions workflow runs to identify patterns, mistakes, and improvements. Use when asked to "analyze... |
| ecc-security-scan | `ecc-security-scan` | 1.0.0 | Scan Claude Code configuration (.claude/ directory) for security vulnerabilities using AgentShield. Checks CLAUDE.md, se... |
| task-observer | `task-observer` | - |  |

### Platform / Infra / DevOps (18)

| Skill | Slug | Ver | Description |
|-------|------|-----|-------------|
| cloudflare | `cloudflare` | - | Comprehensive Cloudflare platform skill covering Workers, Pages, storage (KV, D1, R2), AI (Workers AI, Vectorize, Agents... |
| wrangler | `wrangler` | - | Cloudflare Workers CLI for deploying, developing, and managing Workers, KV, R2, D1, Vectorize, Hyperdrive, Workers AI, C... |
| workers-best-practices | `workers-best-practices` | - | Reviews and authors Cloudflare Workers code against production best practices. Load when writing new Workers, reviewing ... |
| durable-objects | `durable-objects` | - | Create and review Cloudflare Durable Objects. Use when building stateful coordination (chat rooms, multiplayer games, bo... |
| agents-sdk | `agents-sdk` | - | Build AI agents on Cloudflare Workers using the Agents SDK. Load when creating stateful agents, durable workflows, real-... |
| sandbox-sdk | `sandbox-sdk` | - | Build sandboxed applications for secure code execution. Load when building AI code execution, code interpreters, CI/CD s... |
| cloudflare-email-service | `cloudflare-email-service` | - | Send and receive transactional emails with Cloudflare Email Service (Email Sending + Email Routing). Use when building e... |
| supabase | `supabase` | - | Use when doing ANY task involving Supabase. Triggers: Supabase products (Database, Auth, Edge Functions, Realtime, Stora... |
| supabase-postgres-best-practices | `supabase-postgres-best-practices` | - | Postgres performance optimization and best practices from Supabase. Use this skill when writing, reviewing, or optimizin... |
| ci-cd-and-automation | `ci-cd-and-automation` | - | Automates CI/CD pipeline setup. Use when setting up or modifying build and deployment pipelines. Use when you need to au... |
| shipping-and-launch | `shipping-and-launch` | - | Prepares production launches. Use when preparing to deploy to production. Use when you need a pre-launch checklist, when... |
| git-workflow-and-versioning | `git-workflow-and-versioning` | - | Structures git workflow practices. Use when making any code change. Use when committing, branching, resolving conflicts,... |
| using-git-worktrees | `using-git-worktrees` | - | Use when starting feature work that needs isolation from current workspace or before executing implementation plans - en... |
| astro-developer | `astro-developer` | - | Comprehensive guide for developing in the Astro monorepo. Covers architecture, debugging, testing, and critical constrai... |
| astro-pr-writer | `astro-pr-writer` | - | Write and update Astro pull requests with reviewer-friendly titles and high-signal bodies. Trigger whenever the user ask... |
| find-docs | `find-docs` | - |  |
| deprecation-and-migration | `deprecation-and-migration` | - | Manages deprecation and migration. Use when removing old systems, APIs, or features. Use when migrating users from one i... |
| n8n-automation | `n8n-automation` | 1.0.0 | Designs, builds, debugs, and documents n8n workflows and AI agent automations. Use when the user mentions "n8n," "workfl... |

### Diagrams / Visual Modeling (18)

| Skill | Slug | Ver | Description |
|-------|------|-----|-------------|
| excalidraw-diagram-generator | `excalidraw-diagram-generator` | - | Generate Excalidraw diagrams from natural language descriptions. Use when asked to "create a diagram", "make a flowchart... |
| uml | `uml` | - | Create UML diagrams using PlantUML syntax. Best for software modeling — Class, Sequence, Activity, State Machine, Compon... |
| archimate | `archimate` | - | Create ArchiMate enterprise architecture diagrams using PlantUML stdlib macros. Best for TOGAF viewpoints, layered EA mo... |
| architecture | `architecture` | - | Create layered system architecture diagrams using HTML/CSS templates with color-coded tiers and grid layouts. Best for t... |
| bpmn | `bpmn` | - | Create business process diagrams using PlantUML syntax with BPMN, EIP, and Lean Mapping stencil icons. Best for workflow... |
| canvas | `canvas` | - | Create spatial diagrams with free-positioned nodes using JSON format. Best for concept maps, knowledge graphs, and plann... |
| cloud | `cloud` | - | Create cloud provider architecture diagrams using PlantUML syntax with official AWS, Azure, GCP, and Alibaba Cloud servi... |
| data-analytics | `data-analytics` | - | Create data pipeline and analytics architecture diagrams using PlantUML syntax with database/analytics stencil icons. Be... |
| graphviz | `graphviz` | - | Create directed/undirected graphs using DOT language with automatic layout. Best for dependency trees, call graphs, pack... |
| infocard | `infocard` | - | Create editorial-style information cards using HTML/CSS in Markdown. Best for knowledge summaries, data highlights, even... |
| infographic | `infographic` | - | Create template-based infographics with space-separated key-value syntax (NOT YAML). Best for KPI dashboards, timelines,... |
| iot | `iot` | - | Create IoT architecture diagrams using PlantUML syntax with device and sensor stencil icons. Best for smart home, indust... |
| mindmap | `mindmap` | - | Create hierarchical mind maps using PlantUML @startmindmap syntax. Best for brainstorming, topic decomposition, study no... |
| network | `network` | - | Create network topology diagrams using PlantUML syntax with mxgraph device icons (Cisco, Citrix, etc.). Best for LAN/WAN... |
| security | `security` | - | Create security architecture diagrams using PlantUML syntax with identity, encryption, firewall, and compliance stencil ... |
| vega | `vega` | - | Create data-driven charts with Vega-Lite (declarative) and Vega (programmatic). Best for statistical visualization of nu... |
| mviz | `mviz` | - | A chart & report builder for AI. Use when the user asks to show, display, render, or visualize data as a chart (bar, lin... |
| graphify | `graphify` | - | Use for any question about a codebase, its architecture, file relationships, or project content — especially when graphi... |

### Copywriting / Direct Response (20)

| Skill | Slug | Ver | Description |
|-------|------|-----|-------------|
| copywriting | `copywriting` | - | When the user wants to write, rewrite, or improve marketing copy for any page — including homepage, landing pages, prici... |
| direct-response-copy | `direct-response-copy` | - | Write sales copy that converts — landing pages, VSLs, emails, headlines, CTAs, Meta ads, upsell sequences, and anything ... |
| ad-copy | `ad-copy` | - | Write high-converting Meta (Facebook + Instagram) ad copy — primary text, headlines, descriptions, and UGC/video ad scri... |
| landing-page-copy | `landing-page-copy` | - | Write high-converting short-form landing page copy — bridge pages, pre-sell pages, and landers that sit between ads and ... |
| copychief | `copychief` | - | Review and copychief sales copy, VSLs, emails, ads, and landing pages using direct response principles from top copywrit... |
| compliance-checker | `compliance-checker` | - | Check ad copy, landing pages, VSLs, and emails for platform compliance issues — Meta/Facebook, Google, TikTok, YouTube, ... |
| ogilvy-copywriting | `ogilvy` | - |  |
| copy-anatomy | `copy-anatomy` | 1.0.0 | Reverse-engineers copy into reusable templates. Use when the user wants to 'analyze this copy,' 'create a template from ... |
| copy-editing | `copy-editing` | - | When the user wants to edit, review, or improve existing marketing copy, or refresh outdated content. Also use when the ... |
| stop-slop | `stop-slop` | - | Remove AI writing patterns from prose. Use when drafting, editing, or reviewing text to eliminate predictable AI tells a... |
| de-ai-ify | `de-ai-ify` | 2.0.0 | Remove AI-generated jargon and restore human voice to text. Built from analyzing 1,000+ AI vs human content pieces. |
| ai-humanizer | `ai-humanizer` | 1.1.0 | Detects AI-written text, scores it against a detection rubric, provides line-by-line edit recommendations, and rewrites ... |
| humanizer | `humanizer` | - |  |
| landing-page | `landing-page` | 1.0.0 | Creates landing page copy using modular section templates. Use when the user wants to 'write a homepage,' 'create landin... |
| saas-landing-pages | `saas-landing-pages` | 1.1.0 | Creates complete SaaS landing page drafts using 7 framework templates. Use when the user wants to create a "homepage," "... |
| homepage-audit | `homepage-audit` | - | Full conversion audit for any homepage or landing page. Use when someone asks to "review my homepage," "audit my landing... |
| copywriting | `oztunc-copywriting` | - | When the user wants to write, rewrite, or improve marketing copy for any page — including homepage, landing pages, prici... |
| copy-editing | `oztunc-copy-editing` | - | When the user wants to edit, review, or improve existing marketing copy. Also use when the user mentions 'edit this copy... |
| content-strategy | `oztunc-content-strategy` | - | When the user wants to plan a content strategy, decide what content to create, or figure out what topics to cover. Also ... |
| voice-extractor | `voice-extractor` | - | Extract and document someone's authentic writing voice from samples. Use when someone needs a "voice guide," wants to ca... |

### Marketing / Growth / GTM (40)

| Skill | Slug | Ver | Description |
|-------|------|-----|-------------|
| marketing-plan | `marketing-plan` | - | When the user needs a comprehensive marketing plan for a client, a company they advise, or their own product. Also use w... |
| marketing-ideas | `marketing-ideas` | - | When the user needs marketing ideas, inspiration, or strategies for their SaaS or software product. Also use when the us... |
| marketing-principles | `marketing-principles` | - | Apply timeless marketing and business principles to any problem. Use when someone needs strategic thinking, wants to eva... |
| marketing-psychology | `marketing-psychology` | - | When the user wants to apply psychological principles, mental models, or behavioral science to marketing. Also use when ... |
| marketing-advantages | `marketing-advantages` | 1.0.0 | Identifies a product's marketing advantages and develops strategies to leverage them for growth. Use when the user wants... |
| marketing-product-ideas | `marketing-product-ideas` | 1.0.0 | When the user needs marketing or product ideas grounded in behavioral principles and proven experiments. Use when the us... |
| marketing-loops | `marketing-loops` | - | When the user wants to set up a recurring, self-running marketing workflow — a repeatable loop an AI agent runs on a cad... |
| marketing-council | `marketing-council` | - | When the user wants multiple expert perspectives on a marketing question — a simulated board of advisors staffed by lege... |
| product-marketing | `product-marketing` | - | When the user wants to create or update their product marketing context document. Also use when the user mentions 'produ... |
| product-marketing-metrics | `product-marketing-metrics` | 1.0.0 | Creates complete product marketing measurement frameworks. Use when the user wants to 'measure product marketing,' 'PMM ... |
| product-messaging | `product-messaging` | 1.0.0 | Creates complete messaging frameworks for products. Use when the user wants to 'create messaging,' 'messaging framework,... |
| product-positioning | `product-positioning` | 1.0.0 | Creates complete positioning frameworks for products. Use when the user wants to 'position my product,' 'create position... |
| product-onboarding-activation | `product-onboarding-activation` | 1.0.0 | Designs complete onboarding, activation, retention, and expansion lifecycles for SaaS products. Use when the user mentio... |
| product-launch-gtm | `product-launch-gtm` | 1.0.0 | Guides end-to-end product and feature launches with launch sizing, GTM channel selection, cross-team alignment, and post... |
| positioning-basics | `positioning-basics` | - | Help founders and marketers nail their positioning. Use when someone mentions "positioning," "value proposition," "who i... |
| portfolio-positioning | `portfolio-positioning` | 1.0.0 | Creates positioning, messaging, and brand architecture frameworks for multi-product companies. Use when the user wants t... |
| icp-persona | `icp-persona` | 1.0.0 | Generates ICP and persona documents. Use when the user wants to 'create an ICP,' 'build a persona,' 'buyer persona,' 'us... |
| customer-research | `customer-research` | - | When the user wants to conduct, analyze, or synthesize customer research. Use when the user mentions "customer research,... |
| customer-segments | `customer-segments` | 1.0.0 | Creates customer and user segment documents. Use when the user wants to 'segment customers,' 'customer segments,' 'user ... |
| competitor-profiling | `competitor-profiling` | - | When the user wants to research, profile, or analyze competitors from their URLs. Also use when the user mentions 'compe... |
| competitor-alternatives | `competitor-alternatives` | - | When the user wants to create competitor comparison or alternative pages for SEO and sales enablement. Also use when the... |
| competitors | `competitors` | - | When the user wants to create competitor comparison or alternative pages for SEO and sales enablement. Also use when the... |
| content-strategy | `content-strategy` | - | When the user wants to plan a content strategy, decide what content to create, or figure out what topics to cover. Also ... |
| content-idea-generator | `content-idea-generator` | - | Generate content ideas rooted in positioning. Use when someone needs "content ideas," "what should I post," "blog topics... |
| launch | `launch` | - | When the user wants to plan a product launch, feature announcement, or release strategy. Also use when the user mentions... |
| pricing | `pricing` | - | When the user wants help with pricing decisions, packaging, or monetization strategy. Also use when the user mentions 'p... |
| offers | `offers` | - | When the user wants to design, construct, or improve an offer — the thing they actually sell — including value framing, ... |
| referrals | `referrals` | - | When the user wants to create, optimize, or analyze a referral program, affiliate program, or word-of-mouth strategy. Al... |
| lead-magnets | `lead-magnets` | - | When the user wants to create, plan, or optimize a lead magnet for email capture or lead generation. Also use when the u... |
| free-tools | `free-tools` | - | When the user wants to plan, evaluate, or build a free tool for marketing purposes — lead generation, SEO value, or bran... |
| ab-testing | `ab-testing` | - | When the user wants to plan, design, or implement an A/B test or experiment, or build a growth experimentation program. ... |
| experimentation | `experimentation` | 1.0.0 | Designs, prioritizes, executes, and reviews growth experiments using the ICEEE framework, structured hypothesis formatio... |
| cro | `cro` | - | When the user wants to optimize, improve, or increase conversions on any marketing page or form — including homepage, la... |
| analytics | `analytics` | - | When the user wants to set up, improve, or audit analytics tracking and measurement. Also use when the user mentions "se... |
| attribution | `attribution` | - | When the user wants to figure out which marketing actually drives conversions and revenue, choose or interpret an attrib... |
| performance-marketing | `performance-marketing` | 2.2.0 | Plans, reviews, and optimizes paid advertising campaigns across Google, Meta, LinkedIn, TikTok, YouTube, Reddit, X, Snap... |
| ads | `ads` | - | When the user wants help with paid advertising campaigns on Google Ads, Meta (Facebook/Instagram), LinkedIn, Twitter/X, ... |
| ad-creative | `ad-creative` | - | When the user wants to generate, iterate, or scale ad creative — headlines, descriptions, primary text, or full ad varia... |
| ad-creative | `jaymes-ad-creative` | - | When the user wants to generate, iterate, or scale ad creative — headlines, descriptions, primary text, or full ad varia... |
| seo-audit | `jaymes-seo-audit` | - | When the user wants to audit, review, or diagnose SEO issues on their site. Also use when the user mentions "SEO audit,"... |

### Outreach / Sales / Community (23)

| Skill | Slug | Ver | Description |
|-------|------|-----|-------------|
| cold-email | `cold-email` | - | Write B2B cold emails and follow-up sequences that get replies. Use when the user wants to write cold outreach emails, p... |
| cold-outreach-sequence | `cold-outreach-sequence` | - | Build personalized cold outreach sequences for LinkedIn and email. Use when someone needs to reach prospects, warm up co... |
| prospecting | `prospecting` | - | When the user wants to find, qualify, and build a list of prospects to reach out to — across B2B SaaS, general B2B, or l... |
| clay-gtm-outbound | `clay-gtm-outbound` | 1.0.0 | Designs and optimizes Clay-powered GTM workflows for prospecting, signal detection, outbound email sequences, enrichment... |
| emails | `emails` | - | When the user wants to create or optimize an email sequence, drip campaign, automated email flow, or lifecycle email pro... |
| sms | `sms` | - | When the user wants to plan, build, or optimize SMS or MMS marketing — including welcome flows, abandoned cart texts, po... |
| social | `social` | - | When the user wants help creating, scheduling, or optimizing social media content for LinkedIn, Twitter/X, Instagram, Ti... |
| linkedin-authority-builder | `linkedin-authority-builder` | - | Build a LinkedIn content system for thought leadership. Use when someone needs to establish authority, attract inbound l... |
| linkedin-profile-optimizer | `linkedin-profile-optimizer` | - | Audit and rewrite your LinkedIn profile to attract the right people. Scores each section, rewrites headline and about co... |
| newsletter-creation-curation | `newsletter-creation-curation` | - | Industry-adaptive B2B newsletter creation with stage, role, and geography-aware workflows |
| community-marketing | `community-marketing` | - | Build and leverage online communities to drive product growth and brand loyalty. Use when the user wants to create a com... |
| influencer-marketing | `influencer-marketing` | - | When the user wants to run influencer, creator, or ambassador partnerships to promote their product — finding and vettin... |
| public-relations | `public-relations` | - | When the user wants help with public relations, earned media, press coverage, journalist outreach, or media strategy (no... |
| press-release | `press-release` | 1.0.0 | Creates complete press release packages with newsworthiness evaluation. Use when the user wants to write a 'press releas... |
| co-marketing | `co-marketing` | - | When the user wants to find co-marketing partners, plan joint campaigns, or brainstorm partnership opportunities. Use wh... |
| sales-enablement | `sales-enablement` | - | When the user wants to create sales collateral, pitch decks, one-pagers, objection handling docs, or demo scripts. Also ... |
| revops | `revops` | - | When the user wants help with revenue operations, lead lifecycle management, or marketing-to-sales handoff processes. Al... |
| case-study-builder | `case-study-builder` | 1.0.0 | Creates professional case studies, engagement summaries, and project summaries. Use when the user wants to create a 'cas... |
| case-study-builder | `wagner-case-study-builder` | - | Turn client wins into formatted case studies for proposals, social proof, and sales conversations. Use when someone need... |
| testimonial-collector | `testimonial-collector` | - | Systematically gather, score, and format client testimonials. Use when someone needs social proof, wants to collect feed... |
| tweet-draft-reviewer | `tweet-draft-reviewer` | - | Review tweet drafts in Claude Code against 8 voice rules. Scores 1-10, breaks down every rule, and rewrites anything tha... |
| reddit-insights | `reddit-insights` | - |  |
| last30days | `last30days` | 2.0.0 | Research any topic across Reddit, X, and web from the last 30 days. Get current trends, real community sentiment, and ac... |

### Lifecycle / Retention / Monetization (10)

| Skill | Slug | Ver | Description |
|-------|------|-----|-------------|
| onboarding | `onboarding` | - | When the user wants to optimize post-signup onboarding, user activation, first-run experience, or time-to-value. Also us... |
| signup | `signup` | - | When the user wants to optimize signup, registration, account creation, or trial activation flows. Also use when the use... |
| churn-prevention | `churn-prevention` | - | When the user wants to reduce churn, build cancellation flows, set up save offers, recover failed payments, or implement... |
| paywalls | `paywalls` | - | When the user wants to create or optimize in-app paywalls, upgrade screens, upsell modals, or feature gates. Also use wh... |
| popups | `popups` | - | When the user wants to create or optimize popups, modals, overlays, slide-ins, or banners for conversion purposes. Also ... |
| lifecycle-marketing-campaigns | `lifecycle-marketing-campaigns` | 1.0.0 | Creates lifecycle marketing campaign flows for SaaS, digital products, and service businesses. Use when the user wants t... |
| directory-submissions | `directory-submissions` | - | When the user wants to submit their product to startup, SaaS, AI, agent, MCP, no-code, or review directories for backlin... |
| aso | `aso` | - | When the user wants to audit or optimize an App Store or Google Play listing. Also use when the user mentions 'ASO audit... |
| programmatic-seo | `programmatic-seo` | - | When the user wants to create SEO-driven pages at scale using templates and data. Also use when the user mentions "progr... |
| site-architecture | `site-architecture` | - | When the user wants to plan, map, or restructure their website's page hierarchy, navigation, URL structure, or internal ... |

### Specialty / Meta / Productivity (15)

| Skill | Slug | Ver | Description |
|-------|------|-----|-------------|
| darwin-skill | `darwin-skill` | - | Darwin Skill 2.0 (达尔文.skill 2.0): autonomous skill optimizer, v2.0 integrates Microsoft Research SkillLens (arXiv 2605.2... |
| llm-council | `llm-council` | - | Run any question, idea, or decision through a council of 5 AI advisors who independently analyze it, peer-review each ot... |
| heygen-avatar | `heygen-avatar` | - |  |
| heygen-video | `heygen-video` | - |  |
| heygen-translate | `heygen-translate` | - |  |
| agent-skill-builder | `agent-skill-builder` | - | Quickly creates new Claude Code skills or translates ChatGPT projects into Claude Code skills. Handles skill scaffolding... |
| skill-to-prompt | `skill-to-prompt` | 1.1.0 | Converts Claude skills into ChatGPT Project format (prompt instructions + 1 knowledge file as .docx). Use when user ment... |
| claude-code-setup | `claude-code-setup` | - | Analyze a Claude Code project and recommend practical hooks, MCP servers, plugins, subagents, and automation. Use when s... |
| claude-hud | `claude-hud` | 1.0.0 | Real-time HUD showing context usage, tool activity, agent status, and todo progress in the Claude Code terminal statusli... |
| openclaw | `openclaw` | 1.0.0 | Designs, builds, debugs, and documents OpenClaw workflows, skills, and AI assistant configurations. Use when the user me... |
| vault-cleanup-auditor | `vault-cleanup-auditor` | - | Audit your Obsidian vault in Claude Code — finds stale drafts, empty folders, duplicate filenames, and incomplete files.... |
| daily-briefing-builder | `daily-briefing-builder` | - | Generate a clean morning brief in Claude Code — pulls today's priorities, unposted content, and weather from your vault. |
| plan-my-day | `plan-my-day` | 2.0.0 | Generate an energy-optimized, time-blocked daily plan based on circadian rhythm research and GTD principles |
| meeting-prep-cc | `meeting-prep` | - | Generate a pre-meeting prep brief in Claude Code. Researches participants, pulls vault context, builds agenda, surfaces ... |
| youtube-summarizer | `youtube-summarizer` | 2.0.0 | Automatically fetch YouTube video transcripts, generate structured summaries, and send full transcripts to messaging pla... |

## Invocation Reference

| Tool | Invoke syntax | Skill directory |
|------|---------------|-----------------|
| Claude Code | `/skill-name` or auto-trigger | `~/.claude/skills/skill-name/SKILL.md` |
| Codex CLI | `$skill-name` | `~/.codex/skills/skill-name/SKILL.md` |
| Kimi Code | `$skill-name` | `~/.kimi-code/skills/skill-name/SKILL.md` |
| OpenCode | `$skill-name` | `~/.config/opencode/skills/skill-name/SKILL.md` |
| Universal | (any tool) | `~/.agents/skills/skill-name/SKILL.md` |

## Export

```bash
# JSON (pipe to jq, import into dashboards, feed to other agents)
python scripts/generate-skill-registry.py --json > skill-registry.json

# Regenerate this file from current skills/ directory
python scripts/generate-skill-registry.py

# Route by use case
python scripts/skill-router.py --use-case web-design
python scripts/skill-router.py --all --json
```

---
*Auto-generated 2026-08-30T05:09:01Z from 218 skills across 11 categories.*
