# Admin portal context

- This Next.js backoffice is independent of the Flutter client. Follow its README and package scripts.
- Use server-side authorization and dedicated FastAPI admin endpoints. No service-role credential or privileged operation in the browser.
- For administrative account actions, read `docs/runbooks/admin_user_operations.md` and relevant security/retention rules before changing behavior. Treat live data as sensitive.
- Use the locked Next.js version's local documentation for APIs and run the relevant type/lint/build checks; never run operational actions for validation.
