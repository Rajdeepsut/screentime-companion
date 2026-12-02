# Security policy

ScreenTime Companion handles personal usage data, so privacy bugs are treated as
security bugs.

## Supported versions

| Version | Supported |
| --- | --- |
| `0.1.x` (current development) | Yes |
| Older or unversioned builds | No |

The project is pre-1.0. There is no long-term support branch yet.

## Report a vulnerability privately

**Do not open a public issue for a security or privacy vulnerability.**

Use GitHub's private vulnerability reporting:

https://github.com/Rajdeepsut/screentime-companion/security/advisories/new

If private reporting is unavailable, open a minimal public issue asking for a
private contact method and do not include exploit details or personal data.

Please include:

- A clear description of the issue and its impact.
- Steps to reproduce, or a minimal proof of concept.
- Affected app version/commit and Android version.
- Whether the issue requires a rooted device, ADB access, or a malicious app.
- Any suggested fix, if you have one.

Remove personal usage data, contacts, phone numbers, and message contents from
screenshots and logs.

## What counts as a security or privacy issue

- Reading data beyond the documented Usage access scope.
- Bypassing the Usage access app-op check.
- Sending usage data off the device without the owner's action.
- Exposing one person's report to another person.
- Leaking personal data through logs, backups, screenshots, or crash output.
- An unsafe dependency or build configuration.
- A sharing flow that sends data without explicit owner approval.

## Out of scope

- Bugs in Android itself, WhatsApp, or a manufacturer's firmware.
- Attacks that require a rooted or physically compromised device.
- Social engineering, shoulder surfing, or someone using an unlocked phone.
- Denial of service against your own device.
- Missing hardening that has no demonstrated privacy or data impact.

## Our commitment

- We aim to acknowledge reports within seven days.
- We will investigate, fix, and document confirmed issues as quickly as practical.
- We will credit reporters who want credit, unless they prefer to remain anonymous.
- This is a volunteer project: there is no bug bounty or paid reward.

## Safe disclosure

Please give the maintainers a reasonable opportunity to fix the issue before
publishing details. Do not access, modify, or retain another person's data while
researching a report.
