# Physical Cards C 1.6 — native pilot evidence

Godot 4.7.2, OpenGL Compatibility 4.5 Mesa llvmpipe, authenticated local Xorg dummy display, actual 1280×720 game framebuffer. The original four PNGs were re-encoded to WebP for compact non-runtime QA evidence; no graphical mockup or generated artwork. Captured from the follow-up working tree on top of `94d2293`, whose visual fix is included in the accompanying commit.

Initial native frame revealed Label screen-space clipping under vertex projection and Hold overlap. Follow-up disables only Label render clipping during projected pose, restores original clip/size on rest, and moves fixed Hold buttons beside Fate Spread. All four states visually reviewed; no missing copy in these frames. Headless D289 validates the restored controls and input state. Audio playback was not heard with Dummy driver; player acceptance is still required.

- [table_two](table_two.webp) — Resting table, relocated Hold controls remain accessible. (original PNG SHA-256 `286dab7468acc355830039f4e42e9218ae608dde21ce0375209a952e31793337`).
- [table_hover](table_hover.webp) — Left offer raised with negative yaw and pitch. (original PNG SHA-256 `8d91ecbe9ba53e2c4e63993fc1e4efcd6aed9f2e50225f6e231ae3493b4ce45d`).
- [table_hover_tilt](table_hover_tilt.webp) — Right offer raised with positive cursor input. (original PNG SHA-256 `9b1f4e546f509aeca187b4fc0352dbbdb30affb940f1363c6744445968d97da9`).
- [table_press](table_press.webp) — Left offer pressed, returned to table contact. (original PNG SHA-256 `6853c319d335d181aa2c6bbb5ff75e6543dd0d1aca22ec6942221d5bee6183f0`).
