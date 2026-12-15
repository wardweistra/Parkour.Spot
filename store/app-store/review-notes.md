# Notes for App Review

Sent by `scripts/release_ios_app_store.py` as the App Review notes (max 4000
characters, everything below the line). The contact details and the demo
account come from `.env` (ASC_REVIEW_*), never from this file.

---
Parkour·Spot is a community map of parkour training spots and events. Browsing the map, spots and events works without an account.

To try the features that need an account (adding a spot, rating, saving spots, lists, check-ins), sign in with the demo account above, or with Sign in with Apple.

Where to find things:
- Explore tab: map and search. Tap a pin for the spot or event.
- Add tab: add a spot (with photos) or propose an event. New events are reviewed by our moderators before they appear.
- Profile tab → Settings → Delete account: deletes the account and its personal data in the app. For accounts with Sign in with Apple, the app also revokes its Apple tokens.

Location is only used while the app is open, to show nearby spots and to place a new spot on the map. Camera and photo access are only used to add photos to a spot or event.

User-generated content: anyone can report a spot or an event from its page. Moderators review reports and can remove spots, events, photos and ratings.
