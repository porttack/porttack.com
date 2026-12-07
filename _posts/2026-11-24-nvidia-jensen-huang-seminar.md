---
layout: post
title: "Nvidia, China and the AI Economy: A Socratic Seminar on Export Controls, Dependence and Accountability"
categories: draft
label: Lesson Plan
lesson_category: society
standards_extra_carrier: socratic_seminar_kit
excerpt: "AI chips reached China through shell companies and rented data centers, the CEO of the company that makes them resigned and was reinstated ten days later with the president in the room, and the economy has started to lean on one company's balance sheet. A three-round Socratic seminar for high school on enforcement, dependence, and whether anyone is too important to hold accountable."
---

<!-- DRAFT NOTES (delete before publishing)
- Date and publish status are yours. Filename date is just today (2026-11-24). The story is moving: House interviews Dec 1 and 2, Senate Banking hearing Dec 3, Nvidia board investigation still open. Running after Dec 3 lets you update paragraphs 13 to 16.
- Three rounds is about 90 minutes with three fishbowls. In one 55-minute period I would do Round 1 and Round 3 and hand Round 2 out as homework, or split over two days. Your call.
- Names and allegations. Huang's own statement admitted an affair (CNBC, Nov 9). The Megaspeed executive is described by a House committee and the NYT as a reported Chinese intelligence asset; Megaspeed denies wrongdoing, Singapore found no basis to prosecute her and barred her re-entry, and CNBC says Singapore had not investigated the alleged intelligence ties. I did not name her in the reading. Paragraph 4 attributes every claim. Facilitator note: if students drift to the affair, redirect to what rule they would want if the facts were different.
- "Pardon." Nothing I read says Huang or Nvidia has been charged. The Justice Department's criminal investigation is of Megaspeed. A pardon only applies to federal crimes, so I framed Round 3 as a hypothetical (paragraph 17). Confirm the "not charged" sentence before use.
- Sources. Round 1: CNBC Nov 9 and Nov 24 pieces (read), plus search summaries of CNBC, NBC News, CNN, Fortune, Tom's Hardware and Reuters on Megaspeed and the Nov 16 Commerce rule. I could not open CNN (blocked). Round 2: one Fortune opinion column (Mark Minevich, Nov 18), which cites CNBC, Bloomberg and Reuters that I did not open. Treat the dollar figures as secondhand. Primary sources to get: Nvidia 10-Q (OpenAI lease guarantee, CoreWeave agreement), Commerce/BIS interim final rule text, Morgan Stanley and UBS notes.
- Not in the reading because I could not verify: reports of a possible SEC accounting probe into Nvidia, the reasons given for the selloff (several blogs tie it to the midterm results and data-center backlash), any IMF or central bank warning (I searched and found none), and any specific harm to workers or pensions. Round 3's "worst thing that could happen" is left for students to supply. If you want a documented example of morals-vs-economy, that is your addition to make.
- Machiavelli sentence in paragraph 18 is mine, not yours. Replace it with your own framing if you prefer.
- Paragraph 1 and 5 were rewritten after your feedback to separate training from inference and switching cost from hard limit. The three obstacles (software, interconnect and memory, supply) come from analysis pieces and a couple of blogs; I'm confident in the shape but not the numbers, so I kept numbers out. The training-on-American-model-outputs point (distillation) is in the facilitator questions only. It is alleged by labs and I did not verify current cases.
- Paragraph 5 (why China wants the chips) is the weakest sourced. Soften or cut if you can't check it. The claim about China blocking shipments is also thin.
- Three corners for Round 1 are in the kit link. Round 2 uses a lean (1 to 10) only. Round 3 corners, set by hand: A Hold them accountable regardless. B Spare them. C Spare them only on conditions.
- No slides yet. The reveal is a placeholder. I did not write your opinion.
- Add this slug to learn/_standards/carriers/porttack-society.json and run tools/publish_standards.sh.
-->

My students use Nvidia's chips every day and mostly could not name the company. This month the chips the US tried to keep out of China showed up there anyway, the CEO resigned, and ten days later he was back with the president of the United States in the room. Before I say anything, my students read three short packets, argue three different questions, and I try to change their minds between rounds.

The format is in the [Socratic Seminar Kit](/socratic-seminar-kit/?topic=Nvidia%2C%20China%20and%20the%20AI%20Economy&a=Block%20it%20all&b=License%20with%20limits&c=Sell%20freely&entry=Name%20something%20you%20use%20every%20week%20that%20runs%20on%20a%20chip%20you%20could%20not%20name%20the%20company%20behind.%20What%20would%20happen%20to%20it%20if%20that%20company%20stopped%3F&exit=Write%20one%20rule%20about%20who%20gets%20held%20accountable%20when%20a%20company%20everyone%20depends%20on%20breaks%20the%20rules.): the norms, the fishbowl, and the three tickets. This page has the readings and questions.

## Learning goals

By the end of the seminar, students can:

1. Explain how restricted chips still reached Chinese companies (buying through other countries, and renting), and why a rule about who owns a chip misses who uses it.
2. Explain the difference between training a model and running one, and use it to say why Chinese companies want Nvidia chips even though they release open models. Say which obstacles are switching costs and which are hard limits.
3. Describe a circular financing arrangement in their own words and trace who is exposed if it fails, nationally and internationally.
4. Argue both sides of whether a company or person is too important to be held to the rules, and name a real person hurt by each choice.
5. Discuss as a group: cite the text, build on others, and change a position when the evidence changes.

## Materials

- **Handout:** [print the two-sided handout with this seminar's questions and Round 1 choices filled in](/socratic-seminar-handout/?topic=Nvidia%2C%20China%20and%20the%20AI%20Economy&a=Block%20it%20all&b=License%20with%20limits&c=Sell%20freely&entry=Name%20something%20you%20use%20every%20week%20that%20runs%20on%20a%20chip%20you%20could%20not%20name%20the%20company%20behind.%20What%20would%20happen%20to%20it%20if%20that%20company%20stopped%3F&exit=Write%20one%20rule%20about%20who%20gets%20held%20accountable%20when%20a%20company%20everyone%20depends%20on%20breaks%20the%20rules.). The front is the entry ticket; the back is the observer organizer and the exit ticket.
- **Readings:** three packets below. Print each on its own half-sheet and hand them out one round at a time so nobody reads ahead.

<style>
.seminar-reading{border:1px solid rgba(128,128,128,.35);border-radius:8px;margin:1.5rem 0;overflow:hidden;font-style:normal;}
.seminar-reading__bar{display:flex;align-items:center;justify-content:space-between;gap:.5rem;padding:.5rem .9rem;background:rgba(128,128,128,.12);border-bottom:1px solid rgba(128,128,128,.25);}
.seminar-reading__label{font-size:.75rem;letter-spacing:.05em;text-transform:uppercase;font-weight:700;opacity:.7;}
.seminar-reading__copy{display:inline-flex;align-items:center;justify-content:center;padding:.3rem;border:1px solid rgba(128,128,128,.4);border-radius:6px;background:transparent;color:inherit;cursor:pointer;opacity:.7;line-height:0;}
.seminar-reading__copy:hover{opacity:1;}
.seminar-reading__copy.is-copied{color:#2e7d32;border-color:#2e7d32;opacity:1;}
.seminar-reading__body{padding:1rem 1.15rem;line-height:1.6;font-style:normal;}
.seminar-reading__body p{margin:0 0 .75rem;font-style:normal;}
.seminar-reading__body p:last-child{margin-bottom:0;}
.seminar-reading__title{font-weight:700;font-size:1.05rem;margin:0 0 .9rem;}
.seminar-reading__body blockquote{margin:0 0 .9rem;padding:.4rem .9rem;border-left:3px solid rgba(128,128,128,.5);font-style:normal;}
</style>

<div class="seminar-reading">
<div class="seminar-reading">
  <div class="seminar-reading__bar">
    <span class="seminar-reading__label">Round 1</span>
    <button type="button" class="seminar-reading__copy" onclick="copySeminarReading(this)" aria-label="Copy the reading to the clipboard" title="Copy">
      <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="9" width="13" height="13" rx="2" ry="2"></rect><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"></path></svg>
    </button>
  </div>
  <div class="seminar-reading__body">
  <div class="seminar-reading__body">
    <p class="seminar-reading__title">How the Chips Got to China</p>
    <p><strong>1.</strong> AI runs on many kinds of chips: Nvidia's, Google's, Amazon's, AMD's, Huawei's. There are two different jobs. <em>Training</em> builds a model: enormous amounts of math over enormous amounts of data, on thousands of chips working together for weeks. <em>Inference</em> uses a finished model to answer a question, and it can be spread across many smaller machines. Nvidia's newest chips are the best at training, and those are the ones the US limits. Blackwell, the newest generation, is barred from China. Older ones have been allowed in limited cases, with conditions. [VERIFY current rules against Commerce's own pages.]</p>
    <p><strong>2.</strong> Chinese companies have still found ways to use them. The first is buying through other countries. Megaspeed, a company based in Singapore, has reportedly bought more than $4.8 billion of Nvidia chips since June 2024 (reported by the New York Times). Singapore's prime minister said some of the chips Megaspeed bought never physically arrived in Singapore. On November 23 the US Commerce Department put Megaspeed on its trade blacklist, and the Justice Department leads a criminal investigation. Megaspeed says inspections found "no evidence of any violations concerning the illicit transfer of chips or any illegal activities." Singapore is investigating too.</p>
    <p><strong>3.</strong> The second way is renting. US export rules covered who buys and holds the chips. They did not cover who uses them remotely. A Chinese company could rent time on chips in a data center in Thailand or Malaysia, and that was legal. Experts told reporters that smuggling gets you prosecuted while renting does not. A White House official said Moonshot AI used advanced chips through a Thai facility to build a model released in July. On November 16, Commerce issued a rule requiring a license for data centers that provide large amounts of computing power to companies headquartered in China, with 90 days to comply. Former officials say gaps remain.</p>
    <p><strong>4.</strong> The same week, Nvidia's CEO Jensen Huang stepped down. He had admitted to an affair, which reporting says was with an executive at Megaspeed. A House committee called that executive a reported Chinese intelligence asset. That is a claim by a committee and by news reports, not something proven. Nvidia said it had "no reason to believe that either national security or NVIDIA secrets were compromised." An independent investigation by Nvidia's board is still under way.</p>
    <p><strong>5.</strong> Chinese companies also give away AI models. Models like DeepSeek's are "open-weight," which means anyone can download the finished model. A download lets you run it (inference) or adjust it. It does not let you build the next, better one. That is training. So why not train on Huawei's chips? The math is the same, and a Huawei chip can multiply as well as an Nvidia one. Analysts point to three other things. First, software: engineers have spent years writing code for Nvidia's tools, and moving means rewriting it. Second, how fast thousands of chips can talk to each other, and how much fast memory each one has, which matters most in training. Third, supply: China cannot yet make enough advanced chips or memory. The first is a switching cost. The other two are physical limits. [VERIFY: sources were analysis pieces, MIT Technology Review and CFR.]</p>
    <p><strong>6.</strong> China has also reportedly turned some Nvidia shipments away at the border, to protect its own chip industry. [VERIFY.]</p>
    <p><strong>7.</strong> What should the US do about advanced AI chips reaching China?</p>
  </div>
</div>

<div class="seminar-reading">
<div class="seminar-reading">
  <div class="seminar-reading__bar">
    <span class="seminar-reading__label">Round 2</span>
    <button type="button" class="seminar-reading__copy" onclick="copySeminarReading(this)" aria-label="Copy the reading to the clipboard" title="Copy">
      <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="9" width="13" height="13" rx="2" ry="2"></rect><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"></path></svg>
    </button>
  </div>
  <div class="seminar-reading__body">
  <div class="seminar-reading__body">
    <p class="seminar-reading__title">When One Company Is a Bank</p>
    <p><strong>8.</strong> Nvidia's value fell by nearly $2 trillion from its October 6 record, according to a CNBC figure cited in Fortune. When the board brought Huang back, it rose about 31% in one day, to almost $4 trillion. The Nasdaq had its best day since April 2025.</p>
    <p><strong>9.</strong> Nvidia does not only sell chips. It also invests in the companies that buy them. Fortune, citing CNBC, reports that Nvidia guaranteed up to $105 billion of lease payments on an Ohio data center built for its customer OpenAI. It has also agreed to buy unsold computing capacity from CoreWeave, a data center company, through 2032. Mark Minevich, an investor writing a Fortune opinion column, describes the pattern: "Chipmakers invest in AI companies, which buy their chips. Cloud providers invest in AI developers, which commit billions back to cloud. Lenders then finance data centers against those commitments."</p>
    <p><strong>10.</strong> Morgan Stanley projects nearly $570 billion in AI-related borrowing worldwide in 2026, more than double last year. UBS says Nvidia has about $390 billion in supply commitments.</p>
    <p><strong>11.</strong> Minevich writes: "Calling the whole system a Ponzi scheme would be irresponsible, but calling it safe would be worse." He also writes: "Today falls short of a debt crisis." A Bernstein analyst told CNBC about the risk of depending on one person: "We all knew that there was key man risk here. We all chose, and I'm including myself in that. We all kind of chose to just ignore it."</p>
    <p><strong>12.</strong> The reading does not tell you what happens if this comes undone. You will have to work it out. Who lent the money? Who owns the stock? Which countries build the chips, host the data centers, or buy the AI? Who gets hurt first, and who gets hurt last?</p>
  </div>
</div>

<div class="seminar-reading">
<div class="seminar-reading">
  <div class="seminar-reading__bar">
    <span class="seminar-reading__label">Round 3</span>
    <button type="button" class="seminar-reading__copy" onclick="copySeminarReading(this)" aria-label="Copy the reading to the clipboard" title="Copy">
      <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="9" width="13" height="13" rx="2" ry="2"></rect><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"></path></svg>
    </button>
  </div>
  <div class="seminar-reading__body">
  <div class="seminar-reading__body">
    <p class="seminar-reading__title">How Much Should It Matter</p>
    <p><strong>13.</strong> On November 12, Huang resigned. On November 17, Nvidia's chairman said on an earnings call that the board did not intend to bring him back. On November 23, the board voted unanimously to reinstate him. Nvidia said it had "received input from senior levels of the US government" and concluded that his return posed no national security risk. [LINK TO NVIDIA RELEASE]</p>
    <p><strong>14.</strong> President Trump told CNBC: "The board decided to do what we wanted to do." He said he had been "speaking to the board directly and indirectly." Semafor, as reported by CNBC, says he joined a board call. One investor called it "unheard of" for a president to push for a company's CEO to be reinstated.</p>
    <p><strong>15.</strong> A former Nvidia executive of nearly two decades said he wrote to the board asking for Huang's return, and credits Huang with investing in AI before it made money. A petition for his return passed 200,000 signatures, according to its organizers. An analyst said Huang "is the one who sits down with the biggest customers and gets those multi-year orders over the line."</p>
    <p><strong>16.</strong> Three House members said the board's investigation and reinstatement "do not erase the national security threats and questions that must be addressed." Huang is scheduled for closed-door House interviews on December 1 and a Senate hearing on export controls on December 3.</p>
    <p><strong>17.</strong> Suppose the investigations find that rules were broken. Nobody at Nvidia has been charged in anything I have read. [CHECK before use.] The question is not whether it happened. The question is whether, if it did, consequences should be set aside because of how much depends on one person and one company.</p>
    <p><strong>18.</strong> Forget shareholder value. Machiavelli argued that a ruler may have to do wrong to keep the state safe. Is the economic security of millions of people more important than holding one company to the rules? What is the worst thing that could happen to someone if you pick morals first? What is the worst thing that could happen to someone if you pick the economy first?</p>
  </div>
</div>

<script>
var SEMINAR_COPY_ICON='<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="9" width="13" height="13" rx="2" ry="2"></rect><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"></path></svg>';
var SEMINAR_CHECK_ICON='<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="20 6 9 17 4 12"></polyline></svg>';
function copySeminarReading(btn){
  var box=btn.closest('.seminar-reading');
  var el=box?box.querySelector('.seminar-reading__body'):null;
  if(!el){return;}
  var html=el.innerHTML;
  var text=el.innerText.trim();
  function done(){
    btn.classList.add('is-copied');
    btn.innerHTML=SEMINAR_CHECK_ICON;
    setTimeout(function(){btn.classList.remove('is-copied');btn.innerHTML=SEMINAR_COPY_ICON;},1500);
  }
  if(navigator.clipboard&&window.ClipboardItem){
    var item=new ClipboardItem({
      'text/html':new Blob([html],{type:'text/html'}),
      'text/plain':new Blob([text],{type:'text/plain'})
    });
    navigator.clipboard.write([item]).then(done,function(){seminarPlainCopy(text,done);});
  }else if(navigator.clipboard&&navigator.clipboard.writeText){
    navigator.clipboard.writeText(text).then(done,function(){seminarPlainCopy(text,done);});
  }else{
    seminarPlainCopy(text,done);
  }
}
function seminarPlainCopy(text,done){
  var ta=document.createElement('textarea');
  ta.value=text;ta.setAttribute('readonly','');
  ta.style.position='absolute';ta.style.left='-9999px';
  document.body.appendChild(ta);ta.select();
  try{document.execCommand('copy');done();}catch(e){}
  document.body.removeChild(ta);
}
</script>

(Sources: Nvidia's November 23 announcement; CNBC, "What is Megaspeed?" (Nov 9), "Six key questions raised by Jensen Huang's return to Nvidia" and "Jensen Huang is 'too big to fire'" (Nov 24); Fortune, "The AI bubble is cracking" (Nov 18, opinion); reporting by NBC News, Fortune and CNN on Megaspeed and the November 16 Commerce rule. [LINKS])

## Setup for this seminar

- **Round 1 corners.** "What should the US do about advanced AI chips reaching China?" Corner A: **Block it all**, including renting. Corner B: **License with limits.** Corner C: **Sell freely.** Students can argue it does not matter. They just say which corner they would still pick.
- **Round 2.** No corners. Run the fishbowl and take a 1 to 10 lean on "How worried should we be?" Have students draw the web of who owes whom on the whiteboard before you start.
- **Round 3 corners.** "If the investigations find rules were broken, should the consequences be set aside?" Corner A: **Hold them accountable regardless.** Corner B: **Spare them.** Corner C: **Spare them only on conditions.**
- **Entry ticket.** The handout prints this extra question: "Name something you use every week that runs on a chip you could not name the company behind. What would happen to it if that company stopped?"
- **Outer circle.** One observer per round listens for anyone who points to a specific paragraph number. A second listens for anyone who says "he" when they mean the company, or "the company" when they mean him.
- **Guardrail.** This is about rules and incentives. Nobody argues from gossip. If a student goes to the affair, ask what rule they would want if the facts were different.

## Facilitator questions

Back-pocket only. Open each round with one.

**Round 1: Why, why, why**

- Why does the US restrict these chips in the first place? Why does China want them?
- Paragraph 3: smuggling is a crime and renting was legal. Is that a good rule, a loophole, or both? Who should have caught it?
- Paragraph 1: what is the difference between training and inference? Which one is a bigger problem for the US to control, and why?
- Paragraph 5: if China gives its models away, why would it need Nvidia? What is the difference between a recipe and a kitchen?
- Paragraph 5 lists software, chip-to-chip speed and supply. Which of these is a switching cost that goes away with time and money? Which is a hard limit? What would change if China solved each one?
- Optional: Chinese labs are widely reported to train partly on the answers of American models, which is cheaper than raw data. That is a way American technology reaches China that no chip rule touches. Is that a problem? Who would you even make the rule for?
- If you block the chips and China builds its own, who wins? (Ask this twice: once for the US and once for Nvidia.)
- Paragraph 2: Megaspeed denies wrongdoing and Singapore is investigating. What would you need to know before deciding they did it?
- Why would China turn shipments away at the border and also want the chips? Both can be true. How?

**Round 2: The economy**

- Paragraph 8: nearly $2 trillion of value gone, then a 31% jump in a day. What does that tell you about what the price is measuring?
- Draw the loop in paragraph 9. If Nvidia lends to its customers and the customers use it to buy from Nvidia, how do you tell real demand from borrowed demand?
- What does a bank do that Nvidia is starting to do? What do banks have that Nvidia doesn't? (Regulators, capital rules, deposit insurance.)
- If it comes undone: who gets hurt in the US? Which other countries? Who makes the chips, who hosts the data centers, who buys the AI?
- Paragraph 11: the analyst says everyone chose to ignore the risk. Who benefits when everyone ignores it?
- You can't tell from the reading whether this is a bubble. What would you want to know?

**Round 3: How much should it matter**

- Paragraph 14: the president and the board decided on the same thing. Who decided? How would you tell?
- Name a person who is hurt if the market falls further. Name a person who is hurt if the rules are not enforced. Which one is harder to see?
- Paragraph 15 is the best case for keeping him. Paragraph 16 is the best case for not. Which is about the person and which is about the system?
- Would you answer the same way if the company were smaller? If the company were a bank? If the president were someone you disliked?
- Is "too important to hold accountable" ever true? Who decides? What would you want written down in advance?
- Machiavelli says a ruler may do wrong to keep the state safe. Who gets to be the ruler in this story?

**Closing (optional):**

- Has anyone asked you what you think the rule should be?

**After the reveal:**

- Where am I wrong?

## The reveal

*[Your take goes here. Hold it until the last ten minutes and offer it as one opinion among many.]*

## Evidence of learning

All of this is collected during the seminar. Nothing needs a separate quiz.

| Goal | Evidence | What meeting it looks like |
|---|---|---|
| 1. How chips got through | Round 1 fishbowl; entry ticket. | Explains buying through third countries and renting, and says why the first is illegal and the second was not. |
| 2. Why China wants them | Round 1 fishbowl on paragraph 5. | Separates making a model from using one, and mentions software or supply. |
| 3. Circular financing | The whiteboard diagram and Round 2 fishbowl. | Draws a loop with at least three parties and says who is exposed. |
| 4. Both sides of accountability | Round 3 corners and the "name a person hurt" question. | Names one person hurt by each choice and argues the side they disagree with. |
| 5. Discussion | Observer organizer, tally of building on others, and the lean taken before and after each round. | Builds on a peer by name, cites a paragraph, and can say what moved them (or why they held). |

I grade evidence and honesty, not the position landed on. "I changed my mind because of what someone said" is the best possible answer.

## Standards

Common Core ELA (California adoption): SL.9-10.1, SL.9-10.3, RI.9-10.1, RI.9-10.8, W.9-10.1. What each one covers is in the [kit](/socratic-seminar-kit/#common-core-and-california-mandates).

**General seminar standards.** The widget below covers the discourse skills the seminar format itself practices (communicating effectively, reasoned judgment from evidence, perspective-taking, honesty, and questioning your own beliefs), whatever the reading.

{% include license-footer.html %}

{% include standards-alignment.html %}
