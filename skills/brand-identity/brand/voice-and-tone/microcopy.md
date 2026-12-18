# Microcopy

> Status: provisional. Replace with approved examples.

Microcopy is interface content. Treat it as part of the design system.

## Buttons

- `Save changes`
- `Create project`
- `Delete project`
- `Retry upload`

Avoid `OK`, `Submit`, `Yes`, and `Continue` when a specific action can be named.

## Labels and hints

- Labels describe the data: `Billing email`.
- Hints explain format or consequence: `We use this address for receipts.`
- Never use placeholder text as the only label.

## Errors

Formula: **what happened → why → recovery**.

Example:

```text
We could not upload the file because it exceeds the 10 MB limit. Choose a smaller file.
```

Do not expose stack traces, internal IDs, or blame the user.

## Confirmations

```text
Delete this project?
The project and its history will be removed. This cannot be undone.
```

Use a destructive label on the button: `Delete project`.

## Empty states

```text
No reports yet.
Create your first report to see results here.
```

## Notifications

Lead with the change: `Export ready`, `Invitation accepted`, `Payment failed`.
Keep the action close to the message.

## Localization notes

- Complete sentences with named placeholders.
- No concatenated fragments.
- Check plural, gender, and RTL variants with the `i18n` skill.
