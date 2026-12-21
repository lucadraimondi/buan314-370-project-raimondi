# Postmortem

## Task ratings

### 1. Brainstorming research questions — Useful with supervision

- **Evidence:** The idea took me forever to figure out; my project log holds the thought process and research that went into choosing it. AI got me data to make a decision, but brainstorming too hard with AI leaves you more lost than at first.

- **What I had to supply or catch:** The idea itself, and stepping back from AI to think.

### 2. Refining the problem statements — Strong partner

- **Evidence:** AI knew the data better than I did, so refining the descriptive, predictive, and prescriptive statements with it was helpful.

- **What I had to supply or catch:** The decision-maker and what the product should do.

### 3. Searching for data — Strong partner

- **Evidence:** It can go scour everything; the HPWREN camera archive and weather sources came out of that searching.

- **What I had to supply or catch:** Choosing the sunset topic and rejecting sources that did not fit.

### 4. Checking data viability — Useful with supervision

- **Evidence:** I needed to be there and make sure everything was all right; validation passed 23 of 23 checks on Dec 16 after I ran the scripts myself.

- **What I had to supply or catch:** Running the checks and judging whether the data could answer the question.

### 5. Collecting data and recording provenance — Strong partner

- **Evidence:** All the busy work: archive access, provenance, licenses, and how to obtain the data again were recorded as we went.

- **What I had to supply or catch:** Approving the source and the acknowledgement terms.

### 6. Cleaning and preprocessing — Useful with supervision

- **Evidence:** It was helpful, but I needed to be there and help a lot; I ran the cleaning and join scripts myself.

- **What I had to supply or catch:** Keeping all 953 days, the sensitivity check, and running every join.

### 7. Building the codebook — Strong partner

- **Evidence:** I needed AI 100% for this; one row per variable, checked against the data.

- **What I had to supply or catch:** Catching that the model variables were missing from the codebook until Dec 17.

### 8. Exploratory analysis — Useful with supervision

- **Evidence:** That was mostly me, using AI to help me out. I stated expectations before running exploration and dictated the findings after.

- **What I had to supply or catch:** Expectations, findings, and the beautiful cutoff of 70.

### 9. Prototyping the visualizations — Left more to be desired

- **Evidence:** The first figures were really ugly: spacing awful, colors bad, words and numbers overlapping. It was mostly me telling it how I would like it done, and Claude had a much better aesthetic eye.

- **What I had to supply or catch:** Rejecting the first figures, directing the redo, and approving the final six.

### 10. The interactive HTML report — Strong partner

- **Evidence:** That was all AI; I helped out with it and directed that Claude be used mostly for this part.

- **What I had to supply or catch:** Approving the design, the "Try an evening" scene, and checking the numbers.

### 11. Regression models — Strong partner

- **Evidence:** I am not really good at interpreting regression, so I leaned on AI with interpreting that one.

- **What I had to supply or catch:** Predictor choices, expected directions before fitting, scenarios, and the 0.40 alert threshold.

### 12. Version control and GitHub — Useful with supervision

- **Evidence:** That was mostly me; I did not really need AI for that.

- **What I had to supply or catch:** My account, my repository, and running the final replication myself.

### 13. The replication package — Strong partner

- **Evidence:** AI helped me organize everything: master script, README, script table, and fresh-copy notes.

- **What I had to supply or catch:** Running `run_all.R` myself on Dec 20 and confirming the outputs.

### 14. The static report in LaTeX — Strong partner

- **Evidence:** I needed AI's help with that too, including typesetting and compile fixes.

- **What I had to supply or catch:** My interpretation, limitations, and compiling the final PDF in Overleaf myself.

### 15. Preparing the presentation — Not done

- **Evidence:** Professor Levkoff made the recording optional on Dec 9, and I chose not to record one, so there are no slides or recording link.

- **What I had to supply or catch:** The decision not to present.

## Six answers

### Where was the assistant the strongest partner, and what about that task made it so?

AI helped the most with coding, obviously. That was the biggest discrepancy between my skills and AI's skills. It also helped with figuring out a formula for scoring the pictures, which I would not have been able to do by myself, because it's hard to put a number on beauty. AI also helped with the organization of the project in total. It worked as a partner: I would pull together the data, and then it would ask me questions, like which direction I wanted to go or which figures I wanted to use. Where we met in the middle was where decisions had to be made. That was really cool.

### Where did it leave the most to be desired, and what did that cost you?

I made sure to tell it not to make assumptions, because if you rely completely on AI, it would make assumptions or make decisions for you just to get the thing done, and then you don't even know what you're looking at at the end. The scoring was also limited. I think a sunset is more beautiful with clouds and slight blues and pinks and purples, but the formula basically scores how golden the sky is. I'm sure there are beautiful sunsets I just couldn't find because there was no way to score them accurately. The figures cost time too: the first versions were ugly and needed a lot of back and forth, and a different model, before they looked right.

### Describe one mistake by the assistant that you caught, and how you caught it. Then describe one you nearly missed.

It kept saying the best sunset was 20 minutes after sunset, but I kept verifying that and found so many sunsets that were not better 20 minutes after. I think it had to do with the scoring: it would only see the warmth of the pixels as higher scores, so the scoring was just wrong for those evenings. One I nearly missed was the count of beautiful evenings in the interactive report draft: 261 instead of the correct 254 of 953. Checking the numbers against the output tables caught it before it reached the final page.

### Show one prompt from early in the project and one from late, for similar tasks. What changed in how you ask?

At first I was prompting just myself. Then I found it easier for Muse to prompt Claude, because Muse would do a better prompt, get a result from Claude, and get back to me. That was really interesting. Early on I asked directly; late in the project I was directing one AI to brief and check another, and making the decisions myself when they came back.

### Which part of this project could you now do without an assistant? Which part could you not?

With AI now doing all this data stuff, it's really interesting. I didn't know I could do that now, and I couldn't do it before. The part AI could not do itself is the idea. The idea is the most important part: the brainstorming, the interpretation, and also the visualizations. AI can't do those itself.

### In three sentences, what would you tell a student starting this project next term?

Take your time with the idea and with brainstorming the method, and be passionate about the idea and do your research with it. With AI it's easy to go light speed with this project, but it's really nice to take it slow, go part by part, and understand everything so it feels like your work. That's what I would do, because it makes me feel more proud of myself.
