<!--
SYNC IMPACT REPORT
==================
Version change: (none) → 1.0.0
Added sections:
  - Core Principles (I–V): Code Quality, Test-First, UX Consistency,
    Performance Requirements, Simplicity & Maintainability
  - Quality Gates
  - Development Workflow
  - Governance
Templates updated:
  - .specify/templates/plan-template.md  ✅ Constitution Check gates added inline (see below)
  - .specify/templates/spec-template.md  ✅ Success Criteria aligned with perf/quality principles
  - .specify/templates/tasks-template.md ✅ No structural changes required; principle-driven
    task categories (test tasks, perf benchmarks, a11y) already supported
Deferred TODOs:
  - TODO(PROJECT_NAME): No README or project manifest found; replace "My Project" with
    the real project name once established.
Follow-up:
  - Add project-specific performance baselines (current p95 latency, bundle size cap,
    coverage threshold) once initial tech stack is confirmed.
-->

# My Project Constitution

## Core Principles

### I. Code Quality (NON-NEGOTIABLE)

All code merged to the main branch MUST satisfy the following gates:

- **Static analysis**: Linting and type-checking MUST pass with zero errors.
- **Single responsibility**: Every function, class, and module MUST have exactly one clear purpose; multi-responsibility constructs MUST be refactored before merge.
- **Cyclomatic complexity**: No function MUST exceed a complexity score of 10; violations require documented justification.
- **Documentation**: All public APIs, exported functions, and non-obvious behaviors MUST carry inline documentation.
- **No dead code**: Commented-out code blocks and unused exports MUST be removed before merge.
- **Dependency hygiene**: Every new dependency MUST be pinned, security-scanned, and team-approved; transitive dependency audits MUST run in CI.
- **Peer review**: Every PR MUST receive at least one substantive review from a team member who did not author the change.

Rationale: Unmaintainable code is the single largest long-term cost driver. These rules are non-negotiable because their absence compounds silently until the cost becomes unbearable.

### II. Test-First Development (NON-NEGOTIABLE)

Testing is not optional — it is the proof that the software works.

- **TDD cycle MUST be followed**: Write test → confirm it fails → implement → confirm it passes → refactor.
- **Coverage floor**: Line and branch coverage MUST not fall below 80%; critical business-logic paths MUST reach 100%.
- **Unit tests**: All business logic MUST have unit tests that run without I/O or network access.
- **Integration tests**: Every service boundary and external API contract MUST have integration tests that run against real dependencies (no mocks for integration suites).
- **Determinism**: Flaky tests MUST be fixed or deleted; a test that sometimes passes is worse than no test.
- **Readability**: Test names MUST describe the behavior under test in plain language (format: `given_<state>_when_<action>_then_<outcome>`).
- **CI gate**: The full test suite MUST pass before any PR can be merged.

Rationale: Tests written after the fact are optimistic; tests written first are contracts. The TDD discipline ensures that testability is designed in, not bolted on.

### III. User Experience Consistency (NON-NEGOTIABLE)

Every user-facing surface MUST feel like it belongs to the same product.

- **Design system**: All UI components MUST source colors, spacing, typography, and iconography exclusively from the project design token set; hardcoded style values are forbidden.
- **State handling**: Every component that loads data MUST explicitly render loading, empty, and error states; unhandled states are bugs.
- **Error messages**: User-visible error messages MUST be actionable, written in plain language, and consistent in tone; technical stack traces MUST never be surfaced to end users.
- **Navigation**: Navigation patterns MUST follow platform conventions (e.g., web history API, iOS back-stack); surprising or non-standard navigation requires UX review and documented rationale.
- **Accessibility**: All user-facing features MUST conform to WCAG 2.1 Level AA; automated accessibility checks MUST run in CI; keyboard navigation MUST work for all interactive elements.
- **Input feedback**: Forms and interactive inputs MUST provide immediate inline validation feedback; delayed or page-level-only validation is not acceptable.

Rationale: Inconsistency is perceived as unreliability. Users who encounter inconsistent interfaces lose trust in the product; that trust is expensive to rebuild.

### IV. Performance Requirements (NON-NEGOTIABLE)

Performance is a feature, not a post-launch concern.

- **API latency**: All HTTP API endpoints MUST respond within **200 ms at p95** under the defined normal-load profile; endpoints exceeding this threshold MUST carry a documented exemption approved by the team.
- **Frontend load**: Initial page load (Time to Interactive) MUST complete within **3 seconds on a simulated 4G connection**; this MUST be validated in CI using Lighthouse or equivalent.
- **Database efficiency**: N+1 query patterns are forbidden; all queries MUST be reviewed for index usage; slow-query logs MUST be monitored and acted on.
- **Bundle discipline**: Frontend bundle size increases above 5% per PR MUST trigger a team review; the total bundle MUST not grow without a corresponding user-value justification.
- **Benchmark regressions**: Performance-critical paths MUST have automated benchmarks; a regression of more than 10% in any benchmark MUST block merge.
- **Memory**: Profiling MUST be run on any change to a hot path; memory leaks detected in profiling or production MUST be treated as P0 bugs.

Rationale: Performance regressions added incrementally are nearly invisible individually but devastating cumulatively. Catching them at the PR level is orders of magnitude cheaper than fixing them in production.

### V. Simplicity & Maintainability

The simplest solution that meets requirements is almost always the best solution.

- **YAGNI**: No abstraction, pattern, or generalization MUST be introduced unless it solves a problem that exists today in at least two concrete cases.
- **Prefer readability**: When a clever optimization and a readable solution perform within 10% of each other, choose the readable solution.
- **Minimal dependencies**: Every new dependency MUST answer: "Could we do this in 50 lines ourselves?" If yes, the dependency MUST be justified by maintenance savings, not convenience.
- **Refactor as you go**: Technical debt identified during feature work MUST be addressed in the same PR or logged as a tracked issue; it MUST not be left as a comment.

Rationale: Complexity accumulates faster than it is removed. Disciplined simplicity is a forcing function that keeps the codebase approachable for new contributors and maintainable over time.

## Quality Gates

All pull requests MUST pass the following gates before merge:

| Gate | Tool / Method | Blocks Merge |
|------|---------------|:------------:|
| Linting + type-check | CI static analysis | Yes |
| Unit test suite | CI (no I/O) | Yes |
| Integration test suite | CI (real deps) | Yes |
| Coverage ≥ 80% | CI coverage report | Yes |
| Accessibility scan | CI (Lighthouse/axe) | Yes |
| Performance benchmark | CI benchmark suite | Yes (>10% regression) |
| Bundle size check | CI bundle analyzer | Yes (>5% increase, unreviewed) |
| Peer review | GitHub PR review | Yes (≥1 approval) |
| Security dependency scan | CI audit | Yes |

## Development Workflow

1. **Branch from main**: Every feature or fix starts on a dedicated branch (`###-short-description`).
2. **Write tests first**: Before any implementation, write tests that describe the intended behavior and confirm they fail.
3. **Implement to green**: Implement only what is required to make tests pass.
4. **Run full quality gates locally**: All CI checks MUST be run locally before opening a PR.
5. **PR description MUST cite principles**: Every PR description MUST reference the constitution principle(s) it satisfies or exempts.
6. **Review and merge**: PRs require at least one approval; the author MUST address all review comments before merging.
7. **No force-push to main**: The main branch is protected; history rewriting is forbidden.

## Governance

This constitution supersedes all other informal team practices and conventions.

**Amendment procedure**:
1. Propose the amendment in writing, citing the principle affected and the motivation.
2. Obtain consensus from the full team (unanimous for NON-NEGOTIABLE principles; majority for others).
3. Document the change with version bump, rationale, and migration plan if existing code is affected.
4. Update all dependent templates and CI configurations within the same PR as the constitution change.

**Versioning policy** (semantic):
- **MAJOR**: Removal or redefinition of a NON-NEGOTIABLE principle.
- **MINOR**: Addition of a new principle or material expansion of guidance.
- **PATCH**: Clarifications, wording improvements, typo fixes.

**Compliance review**: The team MUST conduct a constitution compliance review at the start of each quarterly planning cycle. Violations found in review MUST be treated as tracked debt with an assigned owner and deadline.

**Runtime guidance**: Use `.github/agents/` and `.github/prompts/` for agent-specific execution guidance. This constitution governs intent; those files govern mechanics.

**Version**: 1.0.0 | **Ratified**: 2026-06-07 | **Last Amended**: 2026-06-07
