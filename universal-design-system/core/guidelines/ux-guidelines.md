# UX Guidelines

## Feedback
- A user action should produce a timely, understandable response.
- Place validation feedback close to the field or action that caused it.
- Use global notifications for global/process failures, not ordinary field validation.
- Explain what happened and, when useful, what the user can do next.

## Forms
- Label fields persistently; placeholders are examples, not labels.
- Validate at an appropriate moment and avoid noisy premature errors.
- Preserve valid user input after recoverable failures.
- Make required and optional fields clear.

## Navigation and control
- Keep primary actions predictable and consistently placed.
- Destructive actions require clear consequence communication and an appropriate confirmation pattern.
- Avoid surprising automatic navigation or state changes.

## Loading and empty states
- Use loading indicators when an operation takes long enough to create uncertainty.
- Avoid indefinite spinners without explanation.
- Empty states should explain the absence of content and provide a relevant next action when possible.

## Reminders and notifications
- A reminder must have a clear purpose, timing, and dismissal or completion behavior.
- Do not assume a universal limit of two reminders per day. Frequency is a product policy and should be configurable per application.
- Avoid duplicate reminders and respect user preferences, quiet hours, and platform notification permissions.
