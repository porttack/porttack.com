---
layout: page
title: "Build Lab Day 1: Teacher Run Sheet"
permalink: /build-lab/day-1/
redirect_from:
  - /build-lab-day-1/
---

<!-- DRAFT NOTES (delete before publishing)
Written from the conversation of 2026-12-02 and 2026-12-03 for a first run with about 50 to 60 students in 110 minutes. Nothing here has been run with students.
- The enforcement ladder avoids taking the lab away as a punishment, to match the post's rule that the lab is never a reward or a punishment. Your call.
- One spot per student from the computer number on the Mac (X = number times 20, Z set per class group), on /build-lab/spots/. Two periods in one room need different Z values.
  I don't know what the terrain is along those coordinates at Y 150. Teleport there yourself first.
- Everyone gets the teleport privilege so they can reach a spot in seconds. Flying alone is slow (about 4 blocks a second, as far as I can tell from the
  default settings). Teleport can also land them in rock or water. The whitelist moved out of Day 1 to the setup page, since you are doing it next week.
- /grant teleport, /setpassword, /ban and /kick are built-in commands. Not tried on this server.
- Printable student pages: /build-lab/creative-task/ and /build-lab/exit-ticket/. These, and the rest of this plan, should eventually move to learn.porttack.com. -->

<style>
  @media print {
    table { page-break-inside: avoid; }
    nav, header, footer, .site-header, .site-footer { display: none !important; }
  }
</style>

Part of the [Build Lab plan](/build-lab/). Written for 110 minutes with a class of under 20 (and a neighbor's class of about 30 in the same world), one spot each, on the Luanti server from the [setup page](/build-lab/server-setup/).

Slides for the room (44 slides, with your notes under each): [Day 1 slides](/build-lab/day-1-slides/). Press N for notes, or add `?outline=1` to the address for a printable outline.

The server commands in one copy-and-paste place: [commands page](/build-lab/commands/).

Print these pages:

- This run sheet.
- The [spot finder](/build-lab/spots/), one copy to show on the board and one for you.
- The [creative task](/build-lab/creative-task/), one per student.
- The [exit ticket](/build-lab/exit-ticket/), one per student (two fit on a sheet).

## The goal for today

By the end of class every student has joined the server, built one thing at a spot of their own, said one specific thing about someone else's build, and heard the norms. Everything else is a bonus. The server has never run with this many students, so a smooth join matters more than finishing the plan.

## The night before

**Teleport for everyone.** Students reach their spot by typing a teleport command, which needs the `teleport` privilege. Walking and flying are too slow for spots up to 600 blocks away. In `~/luanti`, check what new accounts get:

```
grep -n default_privs data/main-config/minetest.conf
```

The active line should read `default_privs = interact, fly, teleport` (it's whatever you set before, plus `teleport`). If it doesn't, change it, then restart the server. Edit the line with `nano data/main-config/minetest.conf` and run `docker compose restart`. The privilege is only given to **new** accounts. Anyone who already has an account, such as `TestS`, needs it granted: `/grant TestS teleport` in chat.

Then test as a student: press `T`, type `/teleport 140,150,50`, and press Enter. You should land in the air and fall to the ground. Try spots at both ends of the range.

**Everything else:**

- Check that Luanti 5.15.0 is on the student Macs. Open it on a few and look at the About tab. If a Mac is missing it, see "If a Mac doesn't have Luanti" below.

- Back up the world: `cd ~/luanti && docker compose stop && tar czf ~/luanti-backup-$(date +%F).tgz data/worlds && docker compose start`
- Server Mac plugged in, lid open, `sudo pmset -a sleep 0` set, Docker Desktop running, `docker compose ps` shows `luanti`.
- Write down the server's address (`ipconfig getifaddr en0` on the server Mac) and the port (`30000` for the first world, `30001` for a second one).
- Put your teacher Mac on the same Wi-Fi network as the students. Join as `teacher`, type `/grantme all` once (the owner account doesn't get teleport, bring, rollback or time on its own), then `/time 6000`.
- Teleport to a few spots in your row, such as X 20, 200 and 400 at Z 50. If a spot sits in water, mountains or a cliff, shift your row's Z (and the neighbor's) so the row lands on better ground.
- Agree on Z values with every class that shares the world, and with your own other periods: each class group gets its own Z, such as 50 and 150. Students on the same Macs in two periods must not share a Z.
- Check as a student on another Mac: creative blocks, flying, chat refused.
- Every Mac needs a visible number (tape or a label). Neighbors by computer number are neighbors in the game, so students near each other in the room are near each other in the world. Write the computer number next to each student's name before class.
- Pick three or four World Ops (see below).
- Print the pages above.
- Ask IT to set `enable_sound = false` on the student Macs, or plan to say "mute your Mac" out loud.

## On the board before they walk in

> **Server address:** (the number from the server Mac)  **Port:** ______ (30000 for the first world, 30001 for a second one)
> **Your name:** first name and last initial, like **EricB**
> **Use Join Game. Not Singleplayer.**
> **Sound off.**
> **Your spot:** X = your computer number x 20.   Z = ____ (this class).
> **Type:** /teleport X,150,Z

Show the spot finder on the board, or hand out copies.

## What I announce, and what I expect

Say these out loud before anyone touches a machine. These are the four norms from the plan, plus the rules for how we run the server.

**The four norms**

1. **You build at your own spot. Don't enter or change anyone else's work unless they invite you.** Going into someone else's build is the offense, even before anything breaks.
2. **Nobody comments on anybody's skill level.** Not "you're bad," not "that's easy." Some of you have played for years and some of you have never used this. Both are fine here.
3. **Ask a World Op, not the person next to you.** The World Ops are the students I name out loud, and their only job is to answer how-do-I questions. They don't touch your computer.
4. **When I give the signal, hands off the computer, eyes up.** Same signal every time.

**How we use the server**

5. **Your name is your first name and last initial.** The first letter of your first name is a capital, your last initial is a capital, and everything else is lowercase. For example, EricB. If it's anything else, I'll remove you from the server and you rejoin with the right name.
6. **Join the server. Don't run Luanti by yourself.** If you're in Singleplayer I can't see you or your work, and I'll ask you to join the server. Everything you build for this class is on the server.
7. **Sound off.** Mute your Mac and leave it muted.
8. **You can't chat in the game, and that's on purpose.** Talk out loud. Raise your hand, or get in line to see me. If I'm busy, ask a World Op or another adult.
9. **The first time you join, you choose your password.** Pick one you'll remember and keep it to yourself. If you forget it, I can reset it, but don't tell it to anyone.
10. **Same name every time.** Don't try another one.
11. **Help the people near you, and let them help you.** Help by talking. Don't touch another person's build or their computer.

**Consequences, in order**

1. A reminder, said quietly.
2. I remove you from the server with a command. You can rejoin right away.
3. If someone broke another student's work, I undo it with a command and you and I talk about it. You then help fix it.

I never take the build lab away as a punishment. If a student can't follow the norms, I handle it the way I would any other behavior in class.

**What to expect**

- Students will test chat, and the game will refuse. That's fine.
- A few will use joke or wrong names. Remove them with `/kick NAME`, and they rejoin with the right one.
- Some will fly very high, dig very deep, or build something huge. Let them.
- Someone will go into another spot's build. Norm 1, then fix it with `/rollback` if you need to.
- Forgotten passwords. You can reset one in chat: `/setpassword TestS newpassword`.
- Someone will be in Singleplayer. Compare `/status` (the list of connected names) with your roster. Anyone missing is probably in the wrong tab.
- Joins will be slow on the first try. Each student's Luanti downloads the game's files the first time.
- Spots might sit in water or on a hillside. Students can fly and build there anyway. A few will teleport into rock. Teleport them out with `/teleport NAME X,150,Z`.
- Students will teleport to each other's builds. They can already fly there. Treat it like walking over to see someone's work: hands off.

## Run of show (110 minutes)

| Min | What |
|---|---|
| 0 to 15 | **Off the machines.** Say the norms and server rules above. Hand out the creative task. Show the spot finder and have each student fill in their X, Z and teleport command on the creative task. Name the World Ops. Each student plans their build on the creative task sheet. |
| 15 to 40 | **Join in waves,** by computer number (for example 1 to 10, then 11 to 20). See below. Once in, students fly to their spot, learn to move, place and break a block. |
| 40 to 70 | **Build one thing that tells us one true thing about you.** Every student asks a World Op or me at least one question. |
| 70 to 80 | **Closing gallery.** Each student writes one specific observation about another build. |
| 80 to 85 | **Stand-up break.** Hands off the computers. Check `/status` and `docker stats --no-stream`. |
| 85 to 105 | **Blind Build lite** if the server is stable. Otherwise keep building. See below. |
| 105 to 110 | **Exit ticket,** collected at the door. Hands off the computers, log out. |

### Joining in waves (15 to 40)

Call computers up about ten at a time. With under twenty students you can do two waves. For each wave:

1. They open Luanti and go to **Join Game**, not Singleplayer.
2. They type the address, the port from the board, their name and a password.
3. The first time a name connects, Luanti asks them to confirm the password. They confirm it.
4. They wait for the game to load. It may take a minute while files download.
5. They press `T`, type their teleport command, and press Enter.

While a wave logs in, the others finish planning their build. Check `/status` after each wave and look for anyone missing.

### Build prompt (40 to 70)

Say: "Build something that tells us one true thing about you. It can be big or small. Check your requirements on your sheet. You build at your own spot, and the people near you can help by talking. Ask a World Op if you're stuck."

Students can fly and have every block. You're looking for finished things, not impressive things. Walk the room. Check the requirements list with a few students.

### Closing gallery (70 to 80)

If the classroom mod is installed, `/lock` and then `/gallery` does this for you: every student lands at the next classmate's plot, and pressing `/gallery` again moves everyone along. `/gallery stop` then `/unlock` finishes it. The setup is on the [classroom mod page](/build-lab/classroom-mod/).

Students leave their spot and visit three builds near theirs, keeping hands off. On the back of the creative task they write one specific observation, a named choice, not "cool." Example: "The bridge has two arches and the small one has a flag on it."

### Blind Build lite (85 to 105)

Only start it if most students are connected and nothing is lagging. If not, keep building or add to the gallery.

- Print or sketch six simple reference images: a house with a chimney, a pyramid with a door, a bridge with two arches, a tower with a flag, a staircase, a plain fence with a gate.
- **Round 1 (8 min):** one partner holds an image and the other builds it, without seeing it. No questions. The describer can watch the screen, but can't point or touch the computer.
- **Round 2 (8 min):** swap roles, new image, and questions are allowed.
- **Debrief (4 min):** What did round two have that round one didn't? What was the best question anyone asked, and why?

Pairs are neighbors by computer number, such as 1 and 2, 3 and 4, or you can assign them.

## World Ops

Pick three or four students who are comfortable in the game, and announce their names out loud and have each raise a hand once. There are no lanyards, and students will remember. Their job is to answer how-do-I questions by talking. They don't build for anyone, and they don't touch anyone's computer.

**What they need from you:** nothing extra. They have the same permissions as every student.

**One privilege that helps:** `teleport`, so they can get to a student who needs help. Everyone already has it for finding their spot. A World Op uses `/teleport STUDENTNAME` to go to someone. Nothing else to grant.

**Don't give them:** `shout` (chat stays off), `kick`, `ban`, `bring`, `give`, `rollback`, `server`, `privs`, or anything else. Everyone has `teleport` already. They're helpers, not moderators. Anything beyond answering a question comes to you.

Pick different World Ops at each unit, so it doesn't turn into a permanent group.

## If a Mac doesn't have Luanti

You can install it in under a minute without admin rights. Open Terminal on that Mac and run `uname -m`. It prints `arm64` (Apple Silicon) or `x86_64` (Intel).

Apple Silicon:

```
mkdir -p ~/Applications
curl -L -o /tmp/luanti.zip https://github.com/luanti-org/luanti/releases/download/5.15.0/luanti_5.15.0-macos12.3_arm64.zip
unzip -q /tmp/luanti.zip -d ~/Applications
open ~/Applications/luanti.app
```

Intel: the same lines with `x86_64` in the file name instead of `arm64`. It must be version 5.15.0 exactly, or the server will refuse it.

## If something goes wrong

| What you see | What to do |
|---|---|
| Nobody can connect | Check `docker compose ps` on the server Mac. Check the address and port on the board. Try it yourself from a student Mac. |
| "Protocol version mismatch" | That Mac's Luanti isn't 5.15.0. Move that student to a Mac that is. |
| Server dies | Keep the planning and written observations going on paper. Say that's the plan, and build next time. |
| Server very laggy | Run `docker stats --no-stream`. Stop waves and let the current students settle. |
| Student can't remember a password | `/setpassword NAME newpassword`. |
| Student on the wrong name | `/kick NAME`. They rejoin with the right one. |
| Student not on the server | Probably in Singleplayer. Ask them to use Join Game. |
| Teleport says you aren't allowed | They don't have the `teleport` privilege. `/grant NAME teleport`. |
| Teleport puts someone in rock or water | `/teleport NAME X,150,Z` to move them back up. |
| Can't find the spot | Check the numbers with `F5`, then teleport again. A World Op can help. |

## After class

- Check `docker compose ps` and back up the world again.
- Read the exit tickets (the Day 1 build is their turn-in, along with the creative task sheet). Note who had trouble, what the lag looked like, and what the norms felt like out loud.
- This is a first draft. Change what didn't work.

## Banning, and a whitelist for next week

Luanti already has a ban list. `/ban NAME` bans a name and the Mac's address. `/ban` with no name lists who is banned, and `/unban NAME` lifts it. Use `/kick` first, since a ban can catch a shared Mac. The ban list is a blacklist of what you decide. A whitelist, which admits only a list of names, is a better fit for a class, and the steps are on the [setup page](/build-lab/server-setup/#roster-only-access-optional).
