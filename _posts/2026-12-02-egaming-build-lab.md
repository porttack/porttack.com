---
layout: post
title: "A Self-Hosted Minecraft-Style Build Lab for Teaching Teamwork"
categories: draft
label: Unit Plan
lesson_category: sel
standards_carrier: egaming_build_lab
excerpt_separator: <!--more-->
---

<!-- DRAFT NOTES (delete before publishing)
Built from attic/egaming-soft-skills.md.pdf and attic/egaming-soft-skills-scalable.md.pdf, merged into one post.
- Date and publish status are yours. Filename date is just today (2026-12-02). Category is `draft`.
- ADDITIONS that are not from your PDFs, flagged per CLAUDE.md: the whole "Try it this week" section (50-minute pilot, my timings and
  the describer-sits-beside-the-builder rule), the debrief questions, the "why this works" paragraph on referential communication tasks,
  the reflection prompts, and the "what to watch for in a pilot" list. Cut anything that isn't how you'd say it.
- Technical claims (Docker image tag, mod names, minetest.conf keys, menu labels) come from your PDF or my memory of Luanti. I haven't
  run any of it. Do the Appendix test table before trusting it.
- Standards: the widget at the bottom replaces the appendices in the PDFs. Carrier is learn/_standards/carriers/egaming-build-lab.json
  (source egaming_build_lab, slot 29 in tools/publish_standards_data.py), aligned against every catalog. The widget stays empty until learn
  is committed and pushed, because it fetches from learn.porttack.com. The PDFs' HS California CS codes are off by one against the catalog
  (the PDFs use CSTA 3A numbering under a CA label), and the CA Media Arts and WHST codes have no catalog, so they are not in the widget.
  Details are in the carrier's alignment_log. The new hue (lavender) was not run through validate_palette.js.
- Privacy/compliance section is condensed from your PDF and keeps your "not legal advice" caveat. I added no new legal claims.
- Companion pages added 2026-12-02: /build-lab-day-1/ (printable run sheet, rules and World Ops privileges) and /build-lab-second-world/ (optional). Both are linked from here.
- No images yet. A screenshot of the plot grid or a Blind Build gallery would help.
-->

I've been working out a way to teach teamwork inside a Minecraft-style game that we host ourselves on spare hardware. Students work in assigned teams on building challenges, and the building is the hook. The subject is how to work with people you didn't pick.

<!--more-->

This is a draft. I haven't run any of it. I'm looking for holes.

For running it:

- [Day 1 teacher run sheet](/build-lab-day-1/), with the rules to announce and what World Ops need
- [Day 1 slides](/build-lab-day-1-slides/) for the room, covering the norms and how to get on the server
- Printables: [spot finder](/build-lab-day-1-spots/), [creative task](/build-lab-creative-task/), [exit ticket](/build-lab-exit-ticket/)
- [Server setup on a Mac](/build-lab-server-setup/), and [a second world for another class](/build-lab-second-world/)

## Why a game

Middle schoolers will do a hard collaborative task inside a game that they'd refuse on paper. I don't have to manufacture that engagement. And soft skills need a real task more than they need a lecture. Describing an idea precisely enough that someone else can act on it, disagreeing without making it personal, taking a critique without shutting down, doing your part when nobody's watching. None of those has a worksheet.

These kids also already know each other, which is a problem more than an advantage. They've had years to sort out who's friends, who gets written off, who gets talked over. They have plenty of social information about each other. They need practice using it well.

## Is this just video games?

Fair question. It isn't, for three structural reasons.

1. The building is never open-ended. Every session has a posted objective about a social skill, a constrained challenge, a hard clock, and a written reflection collected at the door.
2. Teams are assigned and reshuffled five times, so students never work only with friends.
3. Every session ends with work shown, critiqued in writing, and defended out loud.

The medium is a game on purpose. Take away the structure and it's a game period. The structure is the course.

## The shape of it

| | |
|---|---|
| Software | [Luanti](https://www.luanti.org/) (formerly Minetest), free and open source, with the VoxeLibre game on top for a Minecraft feel |
| Cost | $0. No licenses, no accounts, no purchase order |
| Student data | Nothing leaves the building |
| Size | 16 to 50 students. Teams of four are the constant |
| Time | A 30 to 60 minute block tail, a 90 to 110 minute block, or occasional full days |
| Biggest risks | Untested, and depending on format it can distort the rhythm of the rest of the week |

### Sizing

| | 16 students | 25 | 40 | 50 |
|---|---|---|---|---|
| Teams | 4 | 6 | 10 | 12 |
| Adults | 1 | 1 | 2 | 2 |
| Rooms | 1 | 1 | 1 to 2 | 2 |
| World Ops | 2 | 2 to 3 | 3 to 4 | 4 |

At the low end, four teams make head-to-head competition thin, and merging rivals gives you capstone teams of eight, which is past the size where everyone has a job. At 16, don't merge. Have each team absorb one member from its rival, or have two teams share one site with a negotiated boundary. The negotiation is the lesson either way.

At the high end, supervision is the real constraint. One adult can't watch 40 screens for quiet unkindness. Above 30 students I'd want two adults.

If teams span two rooms, don't. Chat is off and teams talk out loud, so whole teams sit together. Rebalance rooms at each roster change so nobody gets home turf.

### Time formats

**A. 30 to 60 minutes at the end of a block.** Probably the strongest. The objection is that it's too short, but the planning phase moves earlier in the block, off the machines. Teams sketch on paper during regular class, then build in the tail. The lab is embedded in a normal class instead of being its own day, which dissolves most of the rhythm problem. The cost is less sustained flow, and the coding units get harder because 20 minutes is a short debugging window.

**B. 90 to 110 minutes, weekly.** Best sustained building, best exhibitions, best capstone. But one special day a week distorts the other four. Students count down to it and treat Monday through Wednesday as the days before the good day.

**C. Full days, for events.** Fatigue sets in around hour three, so this isn't a cadence. Use two or three a semester: a launch day that compresses units 1 to 3, and a capstone and showcase day at the end.

My recommendation is A weekly, plus C for launch and showcase.

If you do run B, here are the mitigations in order of usefulness:

1. Run the same opening, closing and attention signal as every other day.
2. Call it a lab, not a treat. Nobody thinks chemistry lab day is special.
3. Thread paper work through the other four days.
4. Never use it as a reward or a punishment. The moment a class earns it for good behavior or loses it for bad, it stops being instruction and becomes a bribe.

## The four norms

Posted, referenced constantly, taught before anyone touches a machine.

1. **You build on your own plot unless you're invited.** Entering uninvited is the offense, not just breaking blocks. Making the boundary the rule means we can address it before anything is destroyed, and it gives quieter kids a line to point to.
2. **Nobody comments on anybody's skill level.** The one with real consequences. There will be kids with a thousand hours next to kids who've barely used a keyboard, and skill shaming is what makes quiet kids stop. It's nearly invisible from the front of the room.
3. **Ask a World Op, not the person next to you.** It protects the asker from feeling stupid and the neighbor from being interrupted.
4. **When the signal sounds, hands off keyboards, eyes up.** Same signal every session, in every room.

**World Ops** are three or four students whose only job is answering how-do-I questions. They don't build for people and they don't touch anyone's mouse. The role covers the fact that I'm not an expert player. It also turns the kid who would otherwise take over a team into an asset, and explaining without taking over is the hardest soft skill on the list. It rotates at every unit boundary so it doesn't harden into a caste. Lanyards, because eleven-year-olds take visible roles seriously.

## Today's rival is April's teammate

Teams reshuffle five times, chosen rather than random. The middle unit is competitive and judged, so there are winners, losers and real rivalry. In the capstone, the two teams that fought hardest against each other get merged into one.

The team they spent a month trying to beat becomes the team they need to finish.

Since these students already know each other, the rosters can do more than shuffle. Students with existing friction can be put together on a task that needs both of them, with a deadline. One sheet of paper tracks who has worked with whom. None of this gets explained until the last session, when I ask them to count how many people in the room they've been on a team with.

California defines the relationship skills competency as establishing, maintaining and restoring healthy relationships, including repairing things after a conflict. This is the restore half, and most SEL instruction never reaches it because it needs a rupture first and most courses can't afford one. I came up with the design first and noticed the match later.

## The twenty units

Written as units, not fixed-length sessions, so they map onto whichever time format you pick. Rosters change at every unit boundary.

**Units 1 to 3: Getting in** (Roster 1: pairs)

1. Norms first, game second. Off the machines: the four norms, what counts as griefing, teams, the worksheet routine, World Ops auditions. Then single-player, just learning to move.
2. Your own plot. First server session, on a numbered plot that belongs to one student. Build something that tells us one true thing about you. Every student asks a World Op at least one question and writes it down.
3. Working next door. Adjacent plots, visible but separate. Closing ritual: name one specific thing your neighbor did well.

**Units 4 to 7: Specification** (Roster 2: new partner each time)

4. Blind Build, round one. One partner holds a reference image, the other builds it unseen, no questions allowed. The results are a disaster, which is the point.
5. Blind Build, round two. Swap roles, new image, questions permitted. The debrief is the lesson: why was round two better?
6. Exhibition one. Reference image displayed beside the reproduction. The gap is the evidence. First Museum District inductions.
7. Written spec handoff. Teams write a build spec on paper, trade with another team, and build what they receive. Nobody talks. It's the closest thing all semester to what writing code feels like.

**Units 8 to 11: Teams, roles, critique** (Roster 3: teams of four, competitive)

8. Constraint build. Rotating roles (Architect, Quartermaster, Timekeeper, Presenter) and one hard constraint, like three block types only. Constraints force conversation in a way open prompts don't.
9. Critique rounds. Teams rotate past each other's plots leaving written feedback with posted sentence starters. The skill is naming something specific instead of "cool" or "bad."
10. Consensus under a clock. The team commits to one direction and logs the disagreement and how they settled it. The log is the assessment, not the build.
11. Revision, then exhibition two. Revise against unit 9's notes, pointing to which note drove which change. Then a judged gallery.

**Units 12 to 16: Instructing the world** (Roster 4: coding pairs drawn from rival teams)

12. Flex. Held for a break, an assembly, or the week something runs long.
13. Commands instead of hands. WorldEdit, a real command language with no syntax errors to fight yet. Driver and navigator pairs, with a mandatory swap every eight minutes, because the swap is the skill and the code is the excuse.
14. Composing commands. Write a sequence on paper, then run it. A callback to unit 7, with a machine as a far less forgiving reader.
15. The seeded bug. First real Lua. Everyone gets the same starter script with the same deliberate bug, so failure is nobody's fault and the pair has to debug together.
16. Explain it, then exhibition three. Each pair explains a working device to another pair, who must modify it. Ends with live demos.

**Units 17 to 20: Capstone** (Roster 5: merged rivals)

17. Planning only. Challenge and rubric revealed, and teams plan entirely on paper. Nobody builds. Unpopular and non-negotiable.
18. Build day one. Teams find out which parts of the plan were fiction. The Timekeeper's halfway check is the first time that role has consequences.
19. Build day two and rehearsal. Every member speaks for at least thirty seconds. Rehearsal isn't optional, and it's where quiet kids get scaffolded instead of skipped.
20. Showcase. An invited audience (admin, families, another grade) walks the world and the museum and judges against the published rubric. Ends with the final reflection and the count of how many people you've been on a team with.

### Showing off, designed

Kids want an audience, and an unstructured gallery walk teaches nothing, so each of these carries a written task.

- **Closing gallery, every session.** Everyone writes one specific observation about another team's build. A named choice, not "cool."
- **Spotlight, every session, about five minutes.** One team, the projector, three minutes.
- **Museum District, continuous.** A permanent protected area preserving the strongest builds with the team's name. It costs nothing and it makes the semester visibly cumulative.
- **Exhibitions, four times.** A whole session as a judged gallery, plus a physical photo wall.

### What a session looks like in the long format

| Min | |
|---|---|
| 10 | Worksheet: objective, warm-up question |
| 5 | Today's challenge, demonstrated |
| 5 | Spotlight: one team presents last week's build |
| 10 | Teams plan on paper. Machines off |
| 40 | Build, visible countdown, adults circulating |
| 15 | Closing gallery, one written observation each |
| 10 | Reflection, collected at the door |

The ten minutes of paper planning before anyone logs in is the most important part and the hardest to protect.

## The sandbox world

A second world, on a second server instance, with no grades attached. Students sometimes just want time doing something they love. But it can't happen in the graded world, because one bored student with a pickaxe can undo a month of somebody else's capstone.

It's creative mode, no plots, no teams, no roles, no worksheet. It's also the best onboarding tool I can think of, it gives the expert students somewhere to be experts, and it gives a destructive impulse a legitimate outlet. Two rules carry over: no skill commentary, and the attention signal still means hands off keyboards. Chat stays off. Say up front that it gets regenerated at each unit boundary. Anything a student wants kept goes in the Museum District.

The line to protect: the sandbox is where free time happens, and the build lab is never a reward and never withheld. Two worlds with two names is what makes that hold. "You can go build in the sandbox" and "we'll do the build lab if you behave" are different sentences, and only the first one is safe to say.

## Survival mode and mobs

Survival has real teaching value. Scarcity produces cooperation better than instruction does. In creative mode "share your materials" is a nice idea. In survival it's a strategy. A shared threat gets two students who won't talk to each other coordinating about a skeleton.

I'd still hesitate, for four reasons:

1. Skill asymmetry gets brutal. The veteran is fully geared in twenty minutes while the novice is still punching a tree.
2. It gives griefing a payoff, since there's finally something worth stealing.
3. Progression wants continuity, and a weekly session means ten minutes of re-orienting every time.
4. In a short block, gathering eats the building.

So I'd put survival in the sandbox and keep the lab in creative. If that goes well, I'd try a budget version for units 8 to 11 only: creative off, but a shared chest holds a fixed material budget. You get the negotiation without the mining. If I enable mobs at all, passive animals only. Farming rewards long-term planning. Hostile mobs generate excitement and then a debrief I can't run because everyone is yelling.

## Safety and supervision

The risk isn't the software. It's middle schoolers finding a place to be unkind where an adult can't see.

- In-game text chat is off. Everyone is in one room talking out loud, which is the only channel I can actually supervise.
- Every student has a protected plot that nobody can build in or destroy without an invitation.
- Block placement and removal are logged, so "someone wrecked my build" becomes a norms conversation instead of a mystery.
- Roster-only access with passwords. The server isn't published anywhere and can't be reached from outside the room.
- Teams are assigned, never chosen, because exclusion is the failure mode nobody can see.
- Above 30 students, two adults.

### Privacy

Not legal advice. Confirm with the district's records officer before relying on any of this.

Self-hosting removes most of the analysis rather than passing it along. There's no vendor, so there's nothing to review and no Data Privacy Agreement to sign. The software is open source and transmits nothing off the local network. FERPA applies normally: worksheets, grades and any logs about identified students are education records under district control. Self-hosting also means the district owns the breach risk, which is the real argument for keeping identifiable information out of the system. Usernames are first name plus last initial or a pseudonym. No emails, no student ID numbers. Logs and the world database stay on district hardware and get wiped at semester's end.

## Try it this week

There is a printable [Day 1 teacher run sheet](/build-lab-day-1/) for a 110-minute first session with a full class, linked at the top of this post. The rest of this section is the smaller version.

You don't need the twenty units or the server rack to find out whether this works. A single session covering units 4 and 5 tests the core idea in about fifty minutes, on one machine you already have.

**Setup (an hour the day before, no purchase):**

1. Install Luanti on your Mac and on the student Macs (`brew install --cask luanti`, or the installer from luanti.org). Every machine must run the same version. A client that's newer than the server will lock a student out.
2. In the Content tab, install VoxeLibre. Create a world with the flat map generator, creative mode on, damage off, PvP off.
3. Host it from the menu on your machine, not public. Write down your LAN IP and the port (30000 by default). Students join with the Join Game tab.
4. Make accounts or just have students pick the name from a list on the board: first name and last initial. Set a password rule that fits your room.
5. Pick six reference images that are easy to describe in blocks: a house with a chimney, a pyramid with a door, a bridge with two arches, a tower with a flag. Print them or put them on slides.
6. Space the build sites far apart on the flat world so nobody wanders into anyone else's. This is your stand-in for protected plots until you install the areas mod.

**Session plan:**

| Min | |
|---|---|
| 0 to 8 | The four norms, said out loud. Assign pairs. Ask students to log in |
| 8 to 10 | Rules for round one: the describer holds the image, the builder never sees it, no questions |
| 10 to 18 | Round one |
| 18 to 22 | Quick look at the results next to the images. Don't say anything yet. Let them laugh |
| 22 to 32 | Round two: swap roles, new image, questions allowed |
| 32 to 42 | Debrief, off the machines |
| 42 to 50 | Each student writes one specific thing their partner did well and one thing they'd do differently as describer |

The describer sits beside the builder and can watch the screen, but can't point or touch the mouse. That's my call, and it's one to test.

**Debrief questions:**

- What did round two have that round one didn't?
- What was the best question anyone asked? What made it good?
- What did the describer say that the builder couldn't act on? What would have worked?
- Where did you assume the other person saw what you saw?

**What to watch for in a pilot:**

- Whether quiet students ask questions in round two, or just wait.
- Whether any pair slides into skill commentary ("you're so bad at this") in spite of the norm.
- How long login and spawn actually take. My estimate is five minutes, and it may be wrong.
- Whether the debrief gets to the point or turns into who built the best house.
- Whether anyone wants to keep playing after the bell, and whether that tells you anything about engagement or only about novelty.

The task isn't new, and that helps. It's the classic referential communication exercise, the same family as the "write exact instructions for making a sandwich" lesson every CS teacher has run. It works because the failure is the evidence. Nobody needs to be told that vague instructions fail when they've watched their own fail in front of a partner. The game makes it a task they want to get right.

## What I'm not sure about

- Whether this holds attention for twenty units or six.
- Whether the rivalry-to-alliance design lands as insight or just reads as the teacher shuffling groups again.
- Whether the supervision holds. Above 30 students the quiet unkindness is the failure I care about most and the one I'm least confident I'd catch.
- Which time format is right. I've argued for the block tail, but I've never run any of them.
- Whether the weekly special day does more damage than the course is worth, if I end up in format B. That objection has the least satisfying answer.
- Units 13 to 16 are the most likely to get cut. There's no drag-and-drop coding interface, so it's typed commands and a little real code, and in a 30-minute format the debugging window may be too short to be anything but frustrating.
- Whether I'm talking myself into this because the technical side is fun to build.

A plan isn't evidence. It's a better place to argue from than an empty page.

## Appendix A: Technical setup

For IT, or for a capable student administrator. If you just want a server running on a Mac, start with the [step-by-step Mac setup](/build-lab-server-setup/). A second class can have its own world on the same Mac; see [a second world for another class](/build-lab-second-world/) (optional).

**Hardware.** Any spare desktop with a multi-core x86 CPU, an SSD and wired Ethernet. Published guidance for a stable server is 4 GB RAM and a dual-core CPU. For 16 to 25 students, a retired desktop with 8 GB. For 25 to 50, a retired gaming PC with 8 to 16 GB and a quad-core. A second box as a cold spare with a nightly copy of the world. A Raspberry Pi 4 on an SD card won't hold 25 or more players, because the limits are single-threaded map generation and SD write speed. Load scales with map generation more than headcount, so a pre-generated, bounded world with a fixed plot grid is why 50 students on modest hardware is realistic.

**Network.** UDP only. No port forwarding, no inbound internet, no DNS entry. Clients connect to the server's LAN IP.

| Port | Instance |
|---|---|
| 30000/udp | Build Lab: the graded world, plot grid, Museum District |
| 30001/udp | Sandbox: free build, regenerated periodically |
| 30002/udp | Dev world, if high school students are writing mods |

Run these as separate containers with separate world directories, so a crashed mod or a griefing spree in one can't touch another.

**Docker.**

```yaml
services:
  luanti:
    image: lscr.io/linuxserver/luanti:5.15.0   # PIN. Must match clients exactly.
    container_name: luanti
    environment: [PUID=1000, PGID=1000, TZ=America/Los_Angeles, "CLI_ARGS=--gameid mineclone2"]
    volumes:
      - /srv/luanti/data:/config/.minetest
    ports:
      - 30000:30000/udp
    restart: unless-stopped

  sandbox:
    image: lscr.io/linuxserver/luanti:5.15.0   # same pin
    container_name: luanti-sandbox
    environment: [PUID=1000, PGID=1000, TZ=America/Los_Angeles]
    volumes:
      - /srv/luanti/sandbox:/config/.minetest
    ports:
      - 30001:30001/udp
    restart: unless-stopped
```

Set `port = 30001` in the sandbox's own config (in this image that's `main-config/minetest.conf` inside the data folder). The compose file's `CLI_ARGS` selects VoxeLibre, which you download into the data folder's `games/` directory; the Mac page has the commands. Version parity between client and server is the number one failure mode, so pin the image tag, then pin the client and exclude it from auto-update.

**Mods**, all from ContentDB: `areas` (per-student plot protection, load-bearing for the whole design), `whitelist` (roster-only access), `xban2`, `worldedit` (builds the plot grid and becomes unit 13 and 14 content), and `mesecons` (includes the Luacontroller for units 15 and 16). Minetest Game is no longer bundled, so install VoxeLibre.

**minetest.conf** for the lab:

```
server_announce = false
max_users = 60                    # set above your largest roster
motd = Build Lab. Your plot is your plot.
disallow_empty_password = true
default_privs = interact          # no "shout", so chat is off
creative_mode = true
enable_damage = false
enable_pvp = false
enable_rollback_recording = true
strict_protocol_version_checking = true
max_block_send_distance = 10      # drop to 8 if 40+ clients rubber-band
active_block_range = 3            # drop to 2 under load
server_map_save_interval = 10.3
```

`enable_rollback_recording` makes griefing traceable, but engine rollback can't undo mod-made changes, so back up the world too.

**Setup tasks.** Pre-generate a bounded flat world and build a numbered plot grid with WorldEdit, one plot per student on the largest roster. Protect each plot to a named player with `areas`. Register the roster and issue passwords on paper. Add a nightly cron: `tar czf /srv/backups/luanti-$(date +\%F).tgz /srv/luanti/data/worlds`.

**Test before committing.**

| Test | Pass |
|---|---|
| Version parity, server logs against client About screen | Identical |
| Unregistered name tries to join | Rejected |
| Player A digs in Player B's plot | Denied |
| Student account tries to chat | No shout privilege |
| Full roster joins within 60 seconds and builds for 20 minutes | No disconnects, dig response under about 250 ms |
| Grief a test plot, then roll it back | Restored, player identified |
| `docker compose down` mid-session, then `up -d` | World intact |
| Restore last night's tarball to a scratch directory and boot it | Yesterday's builds load |
| Reboot the host | Server returns unattended in under 2 minutes |
| Update one client past the server version | Fails to connect |

The full-roster load test is the one not to skip, and it has to run at the largest headcount the room will ever see.

**Multiple classes.** One Luanti server process serves one world, and class periods don't overlap, so one lab instance can serve every class in the building. Give each class a district with numbered plots, and make the Museum District a protected district in the same world. A sixth grader walks past a high schooler's build on the way to their plot. Save the plot grid as a WorldEdit schematic the first time, and adding a class later is one paste: a flat pad, the schematic, `areas` protection, the roster on the whitelist, and a sign at spawn.

Backups: lab nightly, kept 30 days, plus before each unit boundary. Sandbox weekly, best effort. Dev none.

**If the server dies mid-session.** Every session has a paper-planning phase that works with the computers off. On a dead-server day, run planning and critique on paper and build the following week, announced as the plan, not a disaster.

## Appendix B: The Lua unit

The middle school version is four sessions inside a game. The high school version is a real software project. Both need only Lua, a text editor and a server students can break. No compiler, no Gradle, no SDK. A mod is a folder with a `.lua` file in it, and deploying is restarting the server. That's the strongest argument for Luanti over Java modding as a teaching platform: the same concepts without the setup attrition that kills a Java mod unit in week two.

### Middle school: the Mesecons Luacontroller

Mesecons is Luanti's redstone equivalent. The Luacontroller is a placeable block you program in Lua through an in-game window. It has four ports (A, B, C, D), an event model and a small persistent memory table, and it's sandboxed so a student can't crash the server with it. It's event-driven rather than top-to-bottom, which is closer to how most real code behaves. Feedback is physical, since a lamp lights or it doesn't. And the programs are three to eight lines, so a sixth grader can find a bug.

Before any Lua, two sessions of WorldEdit as a command language (`//pos1`, `//pos2`, `//set stone`, `//sphere 8 glass`, `//copy`, `//paste`). It has arguments, coordinates and composition, with no syntax errors yet. Grant WorldEdit only inside team plots.

Four sessions:

1. **Turn something on.** `port.a = true`. Wire a lamp to port A and watch it light.
2. **Respond to something.** Wire a button to port B.
   ```lua
   if event.type == "on" then port.a = true end
   if event.type == "off" then port.a = false end
   ```
3. **Do something on your own.** A blinking light, using `interrupt(2)` and `port.a = not port.a`. The first program that never stops.
4. **Remember something.** A door that opens on the third press.
   ```lua
   if event.type == "on" then
     mem.count = (mem.count or 0) + 1
     port.a = mem.count >= 3
   end
   ```

Each pair builds one working device (a gate, a lock, a light show) and explains it to another pair who must modify it. The explanation is the assessment. Seed the same deliberate bug in a shared starter script, so when it fails it's nobody's fault. It's the cheapest way I know to teach debugging without it getting personal.

Expect these failures, and put them on the board before session 3: `port.A` for `port.a`, `=` where `==` belongs, a missing `end`, and expecting `mem` to survive a server restart. In a short block, cut sessions 1 and 3 and keep 2 and 4. Events and persistent state are the two ideas worth having.

### High school: real Luanti mods

Server-side Lua against the actual mod API, under version control, deployed to a dev server on port 30002. A mod is a directory: `mod.conf`, `init.lua`, `textures/`, a README and a LICENSE. An eight to twelve session arc:

1. Change one thing in an existing mod and restart.
2. Register a node with your own 16x16 texture (a natural hand-off to a graphic arts class).
3. Craft recipes and tables.
4. Behavior over time with ABMs or node timers.
5. Player events.
6. Chat commands and privileges, which is where security thinking starts.
7. Split the mod into multiple files.
8. Code review round, against a posted checklist.
9. Test cases, then another team tries to break it.
10. Publish: choose a license, write the README, credit anything borrowed.
11 to 12. Demo day on a shared server, played by the middle school class. Better audience than a teacher.

Rotate roles at each milestone: Maintainer, API, Behavior, QA and docs. Git is the collaborative tool, and merge conflicts are a soft-skills lesson in a technical costume. Never deploy to the world the younger class uses without a review. That gatekeeping is the lesson about shipping to real users.

A capable student can also own the server: Docker, version pinning, backups, an incident when it goes down mid-class. Pair that with a moderation policy they draft themselves, covering what counts as griefing, the consequences and how appeals work. It will be better than one I'd write for them.

## Appendix C: The 15 to 30 minute format

Too short for the twenty-unit arc, not too short to be worth doing. Every session is a self-contained challenge with one constraint and a clear finish. Skip the paper plan, the spotlight and the worksheet. At fifteen minutes, collecting a reflection costs more than it returns. You do need a persistent world, pre-assigned numbered plots and clients already open.

Challenge bank (run one per session, repeat the ones that land):

1. Speed build a lighthouse, bridge or shop in ten minutes.
2. Three block types only.
3. Copy that: study a structure for 60 seconds, then rebuild it from memory.
4. Blind build lite: eight minutes, one partner describes, no questions.
5. Command golf: build a shape in the fewest WorldEdit commands.
6. Constraint roulette: draw a card (no right angles, must float, fits in 5x5x5, one color).
7. Fix it: improve a deliberately ugly structure, then say what you changed and why.
8. Two-block trade: build only with materials a classmate gives you. The best SEL value per minute here.
9. Scale it: build the same object at 1x and 3x.
10. Guess what I built: communicate through form alone.
11. Make a lamp blink with one Luacontroller.
12. Museum bid: build something you'd nominate for the Museum District, with a peer vote next time.

Challenges 6 through 10 need no knowledge beyond placing blocks, so they work in week one. The Museum District keeps this cumulative without an arc: one induction per session, chosen by a show of hands in the last minute.

This format won't deliver the collaboration standards. Teams with assigned roles and a project timeline need more than twenty minutes. It does deliver communication, critique, observation and negotiation, and it works as a pilot for the longer version.

## Appendix D: Why not Minecraft Education

I'd give up a lot. It has a large, good lesson library, an official esports playbook with rubrics, and instant recognition from every kid in the building. I'm not using it anyway:

1. We're a Google district. It needs Microsoft accounts, so IT would have to stand up a separate identity system and wire it to Google sign-in before one kid logs in.
2. It costs about $5 per student per year. Small, but a recurring purchase order to defend.
3. The Mac build is built for older Intel processors and runs through a compatibility layer Apple has announced it is phasing out. Microsoft hasn't committed to a replacement.
4. They keep removing things. In three years Microsoft dropped the tool that connected its coding editor to regular Minecraft, removed the Python environment and dropped two other editors. Anything I build a unit on might not exist next year.
5. It didn't work. I installed the current version and it wouldn't load its content library, on the school network and off it, on hardware that exceeds the requirements. I do backend engineering for a living and I couldn't get past the front door. If I can't make it run, I'm not putting fifty kids in front of it at 9am.

The trade is a lesson library somebody else wrote, in exchange for software that's free permanently, needs no student accounts, sends no student data anywhere, works when the internet doesn't, can't have its terms changed on me, and that I can fix myself.

Writing the curriculum is the work.
