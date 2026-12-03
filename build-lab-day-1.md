---
layout: page
title: "Build Lab Day 1: Teacher Run Sheet"
permalink: /build-lab-day-1/
---

<!-- DRAFT NOTES (delete before publishing)
Written from the conversation of 2026-12-02 for a first run with about 50 to 60 students in 110 minutes. Nothing here has been run with students.
- The enforcement ladder avoids taking the lab away as a punishment, to match the post's rule that the lab is never a reward or a punishment. Your call.
- Table spots use a 4 by 4 grid of coordinates around the origin. I don't know what terrain the spawn point has. Fly up and look before class.
- /grant teleport for World Ops, /setpassword and /kick are built-in Luanti commands. Not tried on this server.
- The print styles at the bottom put the student reflection sheet on its own page. -->

<style>
  .rs-box { border: 2px solid #333; padding: 0.6em 1em; margin: 1em 0; }
  .rs-box h3 { margin-top: 0; }
  .rs-print-break { page-break-before: always; }
  .rs-sheet { border: 1px solid #333; padding: 1em 1.4em; margin: 1em 0; }
  .rs-sheet .line { border-bottom: 1px solid #333; height: 2.2em; margin: 0.2em 0 0.8em; }
  @media print {
    table, .rs-box, .rs-sheet { page-break-inside: avoid; }
    nav, header, footer, .site-header, .site-footer { display: none !important; }
  }
</style>

Part of the [Build Lab plan](/2026/12/02/egaming-build-lab.html). Written for 110 minutes with about 50 to 60 students in pairs, on the Luanti server from the [setup page](/build-lab-server-setup/). Print this page. The last page is a student sheet.

## The goal for today

By the end of class every student has joined the server, built one thing at a spot of their own, said one specific thing about someone else's build, and heard the norms. Everything else is a bonus. The server has never run with this many students, so a smooth join matters more than finishing the plan.

## The night before

- Back up the world: `cd ~/luanti && docker compose stop && tar czf ~/luanti-backup-$(date +%F).tgz data/worlds && docker compose start`
- Server Mac plugged in, lid open, `sudo pmset -a sleep 0` set, Docker Desktop running, `docker compose ps` shows `luanti`.
- Write down the server's address (`ipconfig getifaddr en0` on the server Mac) and the port, `30000`.
- Put your teacher Mac on the same Wi-Fi network as the students. Join as `teacher` and type `/time 6000`.
- Check each of these as a student on another Mac: creative blocks, flying, chat refused.
- Pick three or four World Ops (see below) and decide your pairs and tables.
- Print the student sheet at the end of this page, one per student.
- Ask IT to set `enable_sound = false` on the student Macs, or plan to say "mute your Mac" out loud.

## On the board before they walk in

Write this where every student can read it:

> **Server address:** (the number from the server Mac)  **Port:** 30000
> **Your name:** first name and last initial, like **EricB**
> **Use Join Game. Not Singleplayer.**
> **Sound off.**

And the table spots, in this form (add a row for each table):

| Table | X | Z |
|---|---|---|
| 1 | -60 | -60 |
| 2 | -20 | -60 |
| 3 | 20 | -60 |
| 4 | 60 | -60 |
| 5 | -60 | -20 |
| 6 | -20 | -20 |
| 7 | 20 | -20 |
| 8 | 60 | -20 |
| 9 | -60 | 20 |
| 10 | -20 | 20 |
| 11 | 20 | 20 |
| 12 | 60 | 20 |
| 13 | -60 | 60 |
| 14 | -20 | 60 |
| 15 | 20 | 60 |
| 16 | 60 | 60 |

Students find their position by pressing `F5` in the game, which shows X, Y and Z on screen. Each table builds within about 10 blocks of its spot. Tables are 40 blocks apart, so nobody is next to anyone else's work.

## What I announce, and what I expect

Say these out loud before anyone touches a machine. These are the four norms from the plan, plus the rules for how we run the server.

**The four norms**

1. **You build at your table's spot. Don't enter or change anyone else's work unless they invite you.** Going into someone else's build is the offense, even before anything breaks.
2. **Nobody comments on anybody's skill level.** Not "you're bad," not "that's easy." Some of you have played for years and some of you have never used this. Both are fine here.
3. **Ask a World Op, not the person next to you.** The World Ops are the students wearing something I can see, and their only job is to answer how-do-I questions. They don't take your mouse.
4. **When I give the signal, hands off keyboards, eyes up.** Same signal every time.

**How we use the server**

5. **Your name is your first name and last initial.** For example, EricB. If it's anything else, I'll remove you from the server and you rejoin with the right name.
6. **Join the server. Don't run Luanti by yourself.** If you're in Singleplayer I can't see you or your work, and I'll ask you to join the server. Everything you build for this class is on the server.
7. **Sound off.** Mute your Mac, or leave headphones off. The game's music is turned off already.
8. **You can't chat in the game, and that's on purpose.** Talk out loud. If you need me, raise your hand.
9. **Pick a password you'll remember and keep it to yourself.** Write it on the line on your student sheet. If you forget it, I can reset it, but don't tell it to anyone.
10. **Same name every time.** Don't register a second name.

**Consequences, in order**

1. A reminder, said quietly.
2. I remove you from the server with a command. You can rejoin right away. This is how I fix a wrong name.
3. If someone broke another student's work, I undo it with a command and you and I talk about it. You then help fix it.

I never take the build lab away as a punishment. If a student can't follow the norms, I handle it the way I would any other behavior in class.

**What to expect**

- Students will test chat, and the game will refuse. That's fine.
- A few will use joke or wrong names. Remove them and have them rejoin.
- Some will fly very high, dig very deep, or build something huge. Let them.
- Someone will go into another table's build. Norm 1, then fix it with `/rollback` if you need to.
- Forgotten passwords. You can reset one in chat: `/setpassword TestS newpassword`.
- Someone will be in Singleplayer. Compare `/status` (the list of connected names) with your roster. Anyone missing is probably in the wrong tab.
- Joins will be slow on the first try. Each student's Luanti downloads the game's files the first time.

## Run of show (110 minutes)

| Min | What |
|---|---|
| 0 to 15 | **Off the machines.** Say the norms and server rules above. Assign pairs and tables. Name the World Ops. Each student sketches on the student sheet what they'll build. |
| 15 to 40 | **Join in waves.** See below. Once in, students walk to their table's spot, learn to move, fly, place and break a block. |
| 40 to 70 | **Build one thing that tells us one true thing about you.** Every student asks a World Op or me at least one question. |
| 70 to 80 | **Closing gallery.** Each student writes one specific observation about a neighbor's build, and names one thing their partner did well. |
| 80 to 85 | **Stand-up break.** Hands off keyboards. Check `/status` and `docker stats --no-stream`. |
| 85 to 105 | **Blind Build lite** if the server is stable. Otherwise keep building. See below. |
| 105 to 110 | **Reflection**, collected at the door. Hands off keyboards, log out. |

### Joining in waves (15 to 40)

Call tables up about five at a time, which is roughly ten students. For each wave:

1. They open Luanti and go to **Join Game**, not Singleplayer.
2. They type the address, port `30000`, their name and a password.
3. The first time a name connects, Luanti asks them to confirm the password. They confirm it.
4. They wait for the game to load. It may take a minute while files download.

While a wave logs in, the others finish their sketch. Check `/status` after each wave and look for odd names. Fix them right away.

### Build prompt (40 to 70)

Say: "Build something that tells us one true thing about you. It can be big or small. Your build has a place at your table's spot. Ask a World Op if you're stuck."

Students can fly and have every block. You're looking for finished things, not impressive things.

### Closing gallery (70 to 80)

Students leave their spot and walk to another table's build, keeping hands off. On the student sheet they write one specific observation, a named choice, not "cool." Example: "The bridge has two arches and the small one has a flag on it." Then each partner writes one thing the other did well.

### Blind Build lite (85 to 105)

Only start it if most students are connected and nothing is lagging. If not, keep building or add to the gallery.

- Print or sketch six simple reference images: a house with a chimney, a pyramid with a door, a bridge with two arches, a tower with a flag, a staircase, a plain fence with a gate.
- **Round 1 (8 min):** one partner holds an image and the other builds it, without seeing it. No questions. The describer can watch the screen, but can't point or touch the mouse.
- **Round 2 (8 min):** swap roles, new image, and questions are allowed.
- **Debrief (4 min):** What did round two have that round one didn't? What was the best question anyone asked, and why?

## World Ops

Pick three or four students who are comfortable in the game, and give each a lanyard or a colored card so they're easy to find. Their job is to answer how-do-I questions by talking. They don't build for anyone, and they don't touch anyone's mouse.

**What they need from you:** nothing, to do the job. They have the same permissions as every student.

**One privilege I'd give:** `teleport`, so they can get to a student who needs help without flying across the map. As `teacher`, in chat:

```
/grant NAME teleport
```

Replace `NAME` with the World Op's exact name. They then use `/teleport STUDENTNAME` to go to someone. They can use fast flight on their own. To take it back, type `/revoke NAME teleport`, and do that when the roles rotate.

**Don't give them:** `shout` (chat stays off), `kick`, `ban`, `give`, `rollback`, `server`, `privs`, or anything else. They're helpers, not moderators. Anything beyond answering a question comes to you.

Pick different World Ops at each unit, so it doesn't turn into a permanent group.

## If something goes wrong

| What you see | What to do |
|---|---|
| Nobody can connect | Check `docker compose ps` on the server Mac. Check the address and port on the board. Try it yourself from a student Mac. |
| "Protocol version mismatch" | That Mac's Luanti isn't 5.15.0. Move that student to a Mac that is. |
| Server dies | Keep the sketching and written observations going on paper. Say that's the plan, and build next time. |
| Server very laggy | Run `docker stats --no-stream`. Stop waves and let the current students settle. |
| Student can't remember a password | `/setpassword NAME newpassword`. |
| Student on the wrong name | `/kick NAME`. They rejoin with the right one. |
| Student not on the server | Probably in Singleplayer. Ask them to use Join Game. |

## After class

- Check `docker compose ps` and back up the world again.
- Note which tables finished, who had trouble joining, and what the lag looked like.
- Write down what the norms felt like out loud. This is a first draft and I'll change it.

<div class="rs-print-break"></div>

## Student sheet: Build Lab Day 1

<div class="rs-sheet" markdown="1">

**My name in the game (first name and last initial):** ______________________

**My password (keep it to yourself):** ______________________

**My table:** ________  **My partner:** ______________________

**Sketch of what I'm going to build:**

<div style="height: 9em; border: 1px solid #333; margin: 0.5em 0 1em;"></div>

**One true thing about me that my build shows:**

<div class="line"></div>

**One specific thing I noticed in someone else's build (what it was, and what choice they made):**

<div class="line"></div>
<div class="line"></div>

**One thing my partner did well:**

<div class="line"></div>

**One thing that confused me today:**

<div class="line"></div>

</div>
