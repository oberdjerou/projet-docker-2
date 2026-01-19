# AI Copilot Instructions - Update Summary

## Overview

✅ **Updated `.github/copilot-instructions.md`** for comprehensive AI agent guidance on the Mini-SI d'Entreprise Docker microservices project.

**File Location:** `.github/copilot-instructions.md`  
**Previous Lines:** 164  
**Updated Lines:** 211  
**New Content:** +47 lines of actionable guidance

## What Was Improved

### 1. Enhanced Architecture Documentation
- ✅ Added complete service descriptions with all 11 services documented
- ✅ Clarified optional services (Kea DHCP, Asterisk) marked in compose
- ✅ Added network topology explanation (172.20.0.0/16, service discovery patterns)
- ✅ Specified hostname patterns and access methods

### 2. Critical Developer Workflows
- ✅ Kept all essential Docker lifecycle commands
- ✅ Added minimal config variant reference (`docker-compose-basic.yml`)
- ✅ Clarified database initialization with risk warnings (⚠️ destroys old database)
- ✅ Emphasized health checks vs. simple service startup

### 3. Project-Specific Conventions
- ✅ Environment variable patterns with real examples
- ✅ Logging and monitoring approach (no centralized system)
- ✅ Service dependency patterns with code examples
- ✅ Volume mount conventions with paths and purposes

### 4. New Workspace Organization Section
This section addresses the confusing abundance of documentation files:

- **Documentation Priority**: Guides agents to ignore 40+ iteration artifacts
  - `DEMARRAGE_*.md`, `VALIDATION_*.md`, `STATUS_*.md`, `SESSION_*.md` marked as superseded
  - Multiple compose file variants (`basic`, `min`, `minimal`, `simple`, `working`) clarified
  
- **Git-Ignored Paths**: Clear guidance on what never to commit
  - `shared/data/` (PostgreSQL, Redis, persistent volumes)
  - `shared/mail/` (user mailboxes)
  - `backup/` (archive files)
  - `.env` and `docker-compose.override.yml` (local overrides)

- **Development vs. Production Patterns**:
  - Local dev: Use `.override.yml` (git-ignored)
  - Production: `.env` only, no overrides
  - Testing: Create `.override.yml` instead of modifying `.env`

### 5. Critical Patterns to Always Follow
Five foundational patterns emphasized:
1. **Service discovery**: Use container hostname, never `localhost:port`
2. **Health checks**: Always `service_healthy`, not `service_started`
3. **Credentials**: Via `${VAR_NAME}` from `.env`, never hardcoded
4. **Volume access**: Use `docker-compose exec`, never modify `shared/data/` directly
5. **Compose files**: Don't mix multiple files (except `.override.yml`)

### 6. Common Mistakes to Avoid
Five critical pitfalls listed with reasons:
- ❌ Assuming standard Docker networking
- ❌ Modifying persistent data on the host filesystem
- ❌ Using `service_started` instead of `service_healthy`
- ❌ Running multiple docker-compose files without override pattern
- ❌ Debugging network issues without checking service hostnames

## Content Structure

The file is organized in 9 main sections:

1. **Project Overview** — What this is, high-level tech stack
2. **Architecture & Service Boundaries** — All 11 services documented with locations, ports, configs
3. **Critical Developer Workflows** — Docker lifecycle, configuration, database, build/deployment
4. **Project-Specific Conventions & Patterns** — Environment vars, logging, dependencies, volumes
5. **Integration Points & External Dependencies** — Database, Redis, Mail, DNS connections
6. **When Making Code Changes** — Modification workflows, testing, debugging
7. **Files to Know** — Primary docs, quick reference, troubleshooting guides
8. **Workspace Organization** — Documentation priority, git-ignored paths, dev vs. production
9. **Critical Patterns & Common Mistakes** — Five patterns to follow, five pitfalls to avoid

## Why These Changes Matter for AI Agents

### Problem Solved: Documentation Abundance
The workspace has **40+ documentation files**, many from iteration/refinement. An unprepared AI agent would:
- Get confused which docs are current vs. deprecated
- Not understand why there are 5+ `docker-compose-*.yml` variants
- Accidentally commit to git-ignored paths
- Make incorrect network assumptions

**Solution:** Clear guidance on what to ignore and which files are authoritative.

### Problem Solved: Non-Standard Docker Patterns
This project uses:
- Custom DNS-resolvable service names (`postgresql.entreprise.local`)
- Health-check-based dependencies (not just service startup)
- Override patterns for local development
- No direct `localhost` access between containers

**Solution:** Explicit patterns documented with code examples.

### Problem Solved: Environment-Specific Differences
Local development (`.override.yml`), testing (temporary `.override.yml`), and production (.env only) have different workflows.

**Solution:** Clear distinctions and recommendations for each scenario.

## Key Sections for AI Agents

When agents work on this codebase, they should:

✅ **Start Here**: Read "Project Overview" + "Architecture & Service Boundaries"  
✅ **For Docker Work**: Reference "Critical Developer Workflows"  
✅ **For Code Changes**: Use "When Making Code Changes" + "Project-Specific Conventions"  
✅ **For Integration**: Check "Integration Points & External Dependencies"  
✅ **To Avoid Mistakes**: Memorize "Critical Patterns to Always Follow" and "Common Mistakes"  
✅ **For Docs**: Trust only files in "Files to Know" section  

## Verification

The updated file:
- ✅ Is properly formatted (standard markdown, no code fences)
- ✅ Contains all original essential content
- ✅ Adds 47 lines of new, actionable guidance
- ✅ Addresses workspace-specific challenges (40+ docs, multiple variants)
- ✅ Includes concrete examples from actual codebase
- ✅ Covers 11 services comprehensively
- ✅ Provides clear guidance on what to ignore
- ✅ Emphasizes project-specific patterns
- ✅ Includes critical pitfalls and how to avoid them

## Implementation Notes

The file was updated by:
1. Preserving all high-quality existing content
2. Adding comprehensive "Workspace Organization" section
3. Enhancing "Files to Know" with proper prioritization
4. Adding "Critical Patterns to Always Follow" section
5. Adding "Common Mistakes to Avoid" section
6. Reorganizing for better AI agent navigation

## Questions for Feedback

Is there anything unclear or incomplete in the following areas?

1. **Architecture Clarity**: Are the 11 services and their roles clear enough?
2. **Workflow Completeness**: Are the Docker lifecycle commands comprehensive?
3. **Convention Coverage**: Are all project-specific patterns documented?
4. **Documentation Guidance**: Is it clear which of the 40+ docs to trust?
5. **Integration Points**: Are database, Redis, and Mail integrations well explained?
6. **Pattern Emphasis**: Are the 5 critical patterns and 5 pitfalls appropriate?
7. **Examples**: Would additional code examples help?
8. **Specificity**: Are file paths and service names specific enough?

---

**Created:** 2024-01-19  
**File:** `.github/copilot-instructions.md`  
**Purpose:** Guide AI coding agents through this microservices architecture
