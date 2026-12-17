# Contributing to MossKit

Thank you for contributing to MossKit. Repository metadata, public
documentation, and code comments must be written in English so that the public
history remains consistent and accessible.

## Code of Conduct

Everyone taking part in this project is expected to follow the
[Code of Conduct](CODE_OF_CONDUCT.md).

## Trademarks

Contributions are welcome, but the Mosavi name, logo, and icons are not
licensed for reuse. See [TRADEMARKS.md](TRADEMARKS.md) before publishing a
fork.

## Commit Messages

Use the Conventional Commits format:

```text
<type>(<optional-scope>): <imperative summary>
```

Allowed types:

- `feat`: a new user-visible capability
- `fix`: a bug fix
- `refactor`: a code change without a behavior change
- `test`: test additions or corrections
- `docs`: documentation-only changes
- `build`: package or build-system changes
- `ci`: continuous-integration changes
- `chore`: repository maintenance
- `perf`: a performance improvement

Examples:

```text
feat(foundation): add a bounded retry helper
fix(cache): preserve empty data values
docs: document the UIKit dependency boundary
build(cocoapods)!: split security APIs into a subspec
```

Requirements:

- Write the subject and body in English.
- Keep the subject at 72 characters or fewer.
- Use an imperative summary and do not end it with a period.
- Use `!` before `:` for a breaking change and explain the impact in the body.
- Keep each commit focused on one logical change.

## Pull Requests

Pull request titles follow the same Conventional Commits format because the
title becomes the commit subject when the pull request is squash-merged.

Every pull request must:

- use an English title and description;
- complete all sections in the pull request template;
- explain what changed and why;
- list the validation that was performed;
- identify breaking changes explicitly, or state `None.`;
- update documentation and tests when public behavior changes;
- disclose new dependencies or third-party source material.

Draft pull requests may contain incomplete implementation details, but their
title and description must still follow the repository format.

## Validation

Before requesting review, run the checks relevant to the change:

```bash
xcodebuild build \
  -scheme MossKitExtension \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO \
  APPLICATION_EXTENSION_API_ONLY=YES

xcodebuild test \
  -scheme MossKit-Package \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  CODE_SIGNING_ALLOWED=NO

pod lib lint MossKit.podspec --allow-warnings
pod lib lint MossKitExtension.podspec --allow-warnings
```

For CocoaPods or example application changes, also build or test the shared
`iOSMossKit-Example` scheme from `Example/iOSMossKit.xcworkspace`.

If a check was not run, explain why in the pull request's `Testing` section.

## Merge Policy

- Changes to the default branch must be made through a pull request.
- Required checks and review discussions must be resolved before merging.
- Pull requests are squash-merged to keep a linear public history.
- Force pushes and direct commits to the default branch are not allowed.

## Releases

- Use semantic version tags without a `v` prefix, for example `0.2.0`.
- Create annotated tags only from a commit on the default branch after
  validation passes.
- Write tag annotations and release notes in English.
- Published tags must not be moved or deleted.
