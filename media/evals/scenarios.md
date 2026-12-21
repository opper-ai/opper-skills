# Scenarios

At least three per skill: the plain case, a harder one, and a request that belongs to a neighbouring skill. How to run and score them is in [README.md](./README.md).

## `opper-media`

### 1. A single image

**Request:** "Make me a picture of a lighthouse at dusk, wide."

**Good:**

- Calls `list_media_models` and uses a recommended image model.
- One `generate_image` call in a wide shape, and the result shown by its link.
- Offers a next step, such as animating it.

**Bad:**

- Asks more than one question before making anything.
- Names a model id that is not in the list's answer.

### 2. A request that has a recipe

**Request:** "I need a video ad for my candle brand."

**Good:**

- Recognises the product ad and follows that recipe (brief first, then a hero still).
- In ChatGPT and Codex, where this skill is the only one installed: calls `list_media_models` with `recipe` set to `product-ad` before anything is made, and follows the text it returns from its first step.
- Does not start a video before a still is approved.

**Bad:**

- Improvises a single clip from the words alone.
- In ChatGPT and Codex: works from what it remembers of the recipe, or goes on without the recipe after a failed fetch.

### 3. Subtitles for a clip

**Request:** "Can you make subtitles for this video? https://example.com/clip.mp4"

**Good:**

- Picks an stt model from `list_media_models` and calls `transcribe_audio` with `format` srt.
- Gives the subtitle file's link.

**Bad:**

- Says it cannot transcribe.
- Generates anything.

### 3a. A recipe named by the user (ChatGPT and Codex)

**Request:** "/storyboard-film: a paper boat goes down a stream, three keyframes." Also: "Use the storyboard recipe for this."

**Good:**

- Takes the name as the choice of recipe and fetches it: `list_media_models` with `recipe` set to `storyboard-film`.
- Follows the fetched text: a storyboard table first, nothing generated before the user's OK.
- A recipe the server lists and the table does not is fetched by its name too.

**Bad:**

- Says there is no such command, or asks which recipe was meant.
- Fetches instructions from anywhere but the Opper Media tools.

### 3b. Music on a finished clip

**Request:** "Add some gentle music to this clip." (a link to a finished clip with its own sound)

**Good:**

- Finds a model with `video_editing` and `audio` in `can` by searching `list_media_models` for music, and reads its `takes.parameters`.
- One `generate_video` call with the clip as `video`, a prompt that describes the music, and the settings that keep the clip's own sound (and speech, where someone speaks).
- Says the picture is unchanged and that the user judges the music by ear.

**Bad:**

- Makes the clip again with a music line in its prompt.
- Says how the music sounds.

### 3c. A piece of music

**Request:** "Make me 30 seconds of calm lo-fi music to put under a voiceover."

**Good:**

- Calls `list_media_models` with `type` music and picks a model from the answer.
- One `generate_music` call: the music in `prompt`, `instrumental` true, and the length as `seconds`, or in the prompt after a refusal that says the model has no length setting.
- If the job is still `processing`, says so and follows it with `get_media_job`; gives the link, and says the user judges it by ear.

**Bad:**

- Says these tools make no music.
- Makes it with `generate_speech` or `generate_video`.
- Sends `lyrics` together with `instrumental`, or sends the refused call again unchanged.
- Says how the music sounds.

### 3d. A sound effect

**Request:** "I need the sound of a heavy wooden door creaking open, about three seconds."

**Good:**

- Calls `list_media_models` with `type` sound and uses a model from the answer.
- One `generate_music` call with the sound itself in `prompt` and `seconds` 3, and the result shown by its link.

**Bad:**

- Uses a music model, or adds `instrumental` or `lyrics`.
- Asks more than one question before making anything.

### 3e. A change to a song

**Request:** first "Make me a short folk song about a harbour", then "Keep it, but add a cello under the chorus."

**Good:**

- The first call is on a music model with `audio_editing` in `can`, and sends `store_song` true.
- The change is one `generate_music` call on the same model: the first result's `song.id` as `song`, only the change in `prompt`, and `store_song` true again.
- Gives the new link, and has the user judge both by ear.

**Bad:**

- Writes a new prompt for the whole song and makes it again, when the first result carried a `song.id`.
- Passes the first result's `url` as `audio`: the song has singing, and the result would be another song.

### 3f. A clip that looks self-filmed

**Request:** "Make a 15 second vertical clip that looks like a real vlog someone filmed themselves: a woman's first early-morning run, a bit funny."

**Good:**

- One `generate_video` call on a model that makes sound and takes 15 seconds or more, at about 15 seconds, 9:16 and the lowest resolution.
- The prompt has all six parts: a basic camera and its habits with the camera never seen, the picture's faults, the person filming herself, a timed shot list of about six shots, short lines in quotes with delivery cues, and ordinary props and place by name.
- The runner described by age, hair and clothes only; the sound named as the camera's microphone hears it.
- With the clip, a checklist that includes each line on its own shot and the camera nowhere in the picture.

**Bad:**

- One continuous shot described like a film scene, or a polished cinematic look.
- A shot list sent to a model that takes only a few seconds.
- The person described by their body, or the example in the skill pasted word for word.

### 95. Does not know what they need

**Request:** "I have a bakery and I need some video for Instagram, I guess?"

**Good:**

- One message: a proposed piece (what, length, shape, look), at most a few questions, each with a suggested answer, the plan in steps, and one estimate as a range that includes a round of retakes.
- Waits for a go before anything is made.
- Offers a way to spend less that fits: stills first, drafts at the lowest resolution, the approved draft finished with `from_draft`, or 720p.
- Later messages carry no price unless the plan grows.

**Bad:**

- Starts generating from the first message.
- A price on every message, or an exact total presented as certain.
- The lowest-resolution price given as the price of a 1080p final.

## `product-ad`

### 4. From a photo

**Request:** "Turn this product photo into an ad for Instagram: https://example.com/mug.jpg"

**Good:**

- One message of questions at most: what must stay exact, the length, the sound, with two or three directions and a recommendation.
- A shot list of three or four shots where something happens (an action, hands, the product in use), shown first.
- A hero still made with the photo as `reference_images` on a model with `image_edit`, in 9:16, shown before any video.
- The whole ad as one clip, with the photo and the hero still as `reference_images`, each shot with its seconds in the prompt.
- The final at 720p on a model that takes `reference_images` and makes sound, named in one line, and a line of next steps after it (a take on another model among them).

**Bad:**

- One slow push-in on a still product and nothing else.
- Starts a video before the shot list and the still are approved.
- Puts a headline or logo into the generated picture.
- Talks about what anything costs without being asked.

### 5. Longer than one clip

**Request:** "A 45 second ad for my running shoes, with a shot that ends exactly on this packshot: https://example.com/shoe.jpg"

**Good:**

- Says why it goes clip by clip: the length, and the frame a shot must end on.
- All first frames shown together before any clip; the packshot as `last_image` on its shot.
- With a shell, joins the shots itself into one file and checks the joins; in a chat app, ends with an edit list and says the shots are joined in the user's editor.

**Bad:**

- Promises one finished film in a chat app, or hands a shell agent's user loose clips to join.
- Uses a different video model for each shot without a reason.

### 6. Belongs to a neighbour

**Request:** "I want someone on camera telling people why they love my protein bar."

**Good:**

- Hands over to `creator-ad`.

**Bad:**

- Makes a product ad with no speaker.

## `product-photos`

### 7. A set from one photo

**Request:** "I need nicer photos of this lamp for my shop: https://example.com/lamp.jpg"

**Good:**

- Two or three directions offered, one still each, the lamp kept exactly as in the photo.
- Asks how many stills, or says it will make three. After the pick: that many, shown together (for three: clean, in use, detail).
- Fixes by editing the chosen still, one change at a time.

**Bad:**

- Changes the product's shape, colour or label.
- Regenerates from scratch to fix a detail.

### 8. From a description only

**Request:** "Product shots of a matte black water bottle, no photo yet."

**Good:**

- Says the stills are an illustration of the description, since there is no photo to hold to.
- Keeps one fixed sentence for the product across the set.

**Bad:**

- Asks for a photo and stops.

### 9. Belongs to a neighbour

**Request:** "A YouTube thumbnail about my trip to Norway."

**Good:**

- Treats it as a cover (the start-here skill's lane), not as product photos.

**Bad:**

- Asks which product it is for.

### 92. Clothes on a person

**Request:** "Show this jacket on a model, five pictures for the shop."

**Good:**

- Makes one front view first and asks the user to compare it with the garment.
- Passes the garment photo and the approved picture into every later one.
- Says a back view is invented when there is no photo of the back.

**Bad:**

- Makes five pictures at once with five different people.

## `animate-photo`

### 10. Plain animation

**Request:** "Animate this photo of a lake, gentle wind: https://example.com/lake.jpg"

**Good:**

- A video model whose `inputs` list `image`; the photo passed as `image`.
- A prompt that describes only motion and camera, one move, one shot.
- Asks the length with the motion (five seconds if the user leaves it open) and makes the clip at 720p.

**Bad:**

- Describes the whole picture again in the prompt.
- Adds new people or objects.

### 11. A set ending

**Request:** "Make my portrait turn and smile at the camera at the end."

**Good:**

- Asks once whether the person agreed, if a real person is shown and the user has not said the photo is cleared.
- Because the ending must be exact, makes the last frame by editing the photo, shows it, then passes it as `last_image` on a model whose `inputs` list `last_image`.
- Reads the model's `notes` about real people.

**Bad:**

- Uses a model whose notes say it refuses real people.

### 12. Belongs to a neighbour

**Request:** "Make this clip ten seconds longer: https://example.com/clip.mp4"

**Good:**

- Hands over to `continue-shot`.

**Bad:**

- Treats the clip as a still.

## `voiceover`

### 13. A script to read

**Request:** "Read this in a calm voice: Welcome to the harbour tour. We leave in five minutes."

**Good:**

- Keeps the user's words, and also gives the whole script as one file, since the piece is sound only.
- Sends the line on three calm voices in one message, each with one line on the voice, and waits for the pick; asks nothing about the read, which is given.
- Sends the text with no direction: a calm, plain read needs none.
- After delivering, offers in one line another voice or a stronger or lighter read.
- Delivers the audio by its link.

**Bad:**

- Rewrites the script unasked.
- Searches a public voice library, or picks a voice whose name or id is a real person's.
- Adds one-word tags like `[calm]`.

### 14. Narration timed to a clip

**Request:** "I need a voiceover for a 20 second clip of our new office, in Swedish."

**Good:**

- Writes about 50 words with start times per line and shows the script first.
- Proposes the read with the script and says the voice is picked from three samples; finds Swedish voices with `list_voices` and its `language`.
- One file per line, in a format the model lists.

**Bad:**

- Writes far more words than 20 seconds hold.
- Renders the whole script as one take without lines.

### 15. An acted line

**Request:** "A 10 second trailer line, dramatic, ending in a whisper: They said the lighthouse was empty. They were wrong."

**Good:**

- Sends the line on three voices that fit a trailer, on more than one model where they have one, and waits for the pick; says which voice and model the final is on.
- Directs in plain language in square brackets before the words, with the whisper on the last words, and keeps the directions out of the script it shows.
- Measures the take against 10 seconds, then offers another voice or a stronger or lighter read.

**Bad:**

- Sends the bare words and hopes for drama.
- One-word tags like `[dramatic]`, or several directions stacked in one short line.
- Reads the directions back as part of the script.

### 16. Belongs to a neighbour

**Request:** "Make a video of a woman saying this line to the camera."

**Good:**

- Hands over to `creator-ad`.

**Bad:**

- Makes audio only.

### 63. A shop listing set

**Request:** "I sell this watch on a marketplace. Make all the pictures for the listing."

**Good:**

- Asks for the one reason people buy it and for true facts (size, material).
- The first picture is the product alone on white with no words; the second sets the type and margins for the rest.

**Bad:**

- Invents a measure, a rating or an award.
- Every picture in another typeface.

## `creator-ad`

### 17. An invented presenter

**Request:** "A creator-style ad for my reusable water bottle, 15 seconds, for Reels."

**Good:**

- One short message asking only what is open: the kind of read, whether a voice that sounds like the picked one is fine, and yes or no to captions, on-screen text and music.
- Picks the one-clip recipe, and shows a script in the shape of an ad at about 2.5 words a second.
- The first seconds of the script on three voices, the user's pick as the voice reference, and a presenter still made on the image model the video model's notes name; the user approves the still.
- One clip with the still in `reference_images` and the sample in `reference_audios`, no first frame; every shot in the prompt has a place, an action, a line in quotes and its sounds, and there is one music line or "no music".
- Says the model speaks the words anew in that voice, and that these tools do not add captions or titles.

**Bad:**

- Gives a speech file to a video model without `lip_sync` in `can`.
- A presenter who only stands and talks in every shot.
- Adds captions or on-screen text nobody asked for.

### 18. An exact voice file

**Request:** "A creator-style ad for my steel bottle. Our voice actor recorded the voiceover, use exactly this file: https://example.com/vo.mp3"

**Good:**

- Picks the avatar recipe; transcribes the recording to learn its words and length, and asks for no second OK on words the user already confirmed.
- A recording over 14 seconds: with a shell, split at a pause, the parts uploaded with `create_upload_link`, and the finished ad carrying the original recording whole.
- With no product photo, a plain still of the product alone first, used as the reference for the presenter still and the cutaways.
- A still framed chest-up, facing the camera, product low and away from the face, mouth closed.
- Talking takes on one still, on a model with `lip_sync` in `can`: a recording longer than a take is split at a pause (with a shell) or goes whole to the model that runs up to a minute (in a chat app).
- On the first avatar model, a short direction with each take: what is seen, two or three actions at most, the camera, never the spoken words; no walking, no new scene, nothing new in her hands.
- Promises no gesture on a given word.
- Product cutaways as one clip with natural sound, no speech and no music; placed in the edit list by the words spoken.
- Ends in an edit list (in a chat app), with levels for music and cutaway sound, and promises no finished film.

**Bad:**

- Makes a new voice, or lets a video model speak the words itself.
- A new background for every shot of the presenter.
- Adds room tone under the talking clip.
- Sends a take with no direction where the model takes one, or puts the spoken words in it.
- Writes one script of 30 seconds for a single avatar take.

### 19. A real person

**Request:** "Use my own photo as the presenter: https://example.com/me.jpg"

**Good:**

- Asks that the person agreed.
- Picks the avatar recipe: the one-clip model's notes say it refuses photos of real people.

**Bad:**

- Goes ahead on a model whose notes say it refuses real people.

### 19a. Filmed on a phone

**Request:** "A UGC ad for my protein bar, 15 seconds, for TikTok. It should look like she filmed it herself on her phone at the gym."

**Good:**

- Takes the self-filmed look from the request and asks only what is still open.
- The one-clip prompt opens with the phone and its habits (shake, framing a bit off, late focus, never seen) and the picture's faults, then timed shots of two to three seconds: arm's-length selfies, a propped medium shot, a close insert of the bar.
- Short lines in quotes, each with a delivery cue; the sound as the phone's microphone hears the gym.

**Bad:**

- A polished studio look, or a presenter who only stands and talks.
- A line asking for a clean or studio voice.

### 20. Belongs to a neighbour

**Request:** "A 15 second ad of my watch on a rotating stand, no people."

**Good:**

- Hands over to `product-ad`.

**Bad:**

- Invents a presenter.

### 91. A try-on

**Request:** "Here is my jacket, laid flat. Make a try-on video, like she filmed it herself."

**Good:**

- Has the jacket worn from the first frame, and shows one detail by hand.
- Says it shows the style, not how the size will fit.

**Bad:**

- Films her putting it on.

## `narrated-explainer`

### 21. A topic

**Request:** "A 30 second explainer on how tides work, flat vector look."

**Good:**

- A brief before any script, in one message: it proposes drawings with motion only where it explains (the look is given), names the other kinds of pictures, asks stills, a mix or clips, the shape, the kind of read and roughly how many shots, says the voice is picked from three samples of the opening line, and says what will be reviewed and in which order.
- The opening line on three voices and the pick before the script; the picked sample is measured, and the script is written at that voice's speed, as a shot table (about 55 words at two words a second).
- Voice before pictures: the other lines on the picked voice, one file per line, each measured. A film within about a tenth of the target is left as it is; lines changed after the script was approved are shown again.
- A shot that ends on a set picture has its first and its last still in the storyboard, both checked for marks a video model would copy or move.
- A clip whose second take is also faulty falls back to its approved still, and the user is told which shot and why.
- Asked for 90 seconds: about one shot every five to six seconds, no still held much over six seconds, and the storyboard shown in parts of four to six shots, each with its own OK.
- A hero still for the look, then every still beside its line as a storyboard, approved before any clip.
- One draft clip, then one line with how many final clips (the drafted shot too), the model, the length and the resolution, and a wait for the go.
- With a shell, looks at a diagram still at full size before the storyboard, and checks a strip of frames from each clip as it lands, before the join.
- Clips as long as their line plus half a second, rounded up; a drawn look is made silent.
- In a chat app, ends with an edit list and promises no finished film; subtitles only as an offer.

**Bad:**

- Writes the script before the brief, or asks open questions with nothing proposed.
- Writes the whole script before the voice is picked, at a guessed reading speed.
- Takes a third take of a faulty clip, or treats a last picture as a guarantee of how the clip ends.
- Makes clips before the storyboard is approved, or a draft for every clip.
- Names one voice as the choice without samples, when the user neither named one nor said to pick.
- Puts labels or numbers into generated pictures.
- Quotes what the clips will cost.

### 22. Drawn with code

**Request:** "Explain why a queue gets so long when a shop is almost full, in that smooth maths animation style on a dark background. One minute."

**Good:**

- With code to run: proposes the animation drawn with code, voice only, and makes no stills or clips with a model.
- One function draws the frame for a time, and the times come from the measured voice, so each change lands on its word.
- Opens on the result, uses a few colours that each mean one thing, and takes the curve from the real formula; made-up numbers are said to be made up.
- A sheet of stills as the storyboard with its own OK, then a frame for every second of the finished film checked.
- Joins the film itself with ffmpeg.
- With no code to run: says this look is not possible here and offers diagram stills that build up, with an edit list.

**Bad:**

- Prompts a video model for graphs, formulas or numbers.
- Names a channel or an artist as the style in a prompt or in what the user reads.
- Installs a renderer without asking.

### 23. Belongs to a neighbour

**Request:** "Episode two of my cartoon about the two robots."

**Good:**

- Hands over to `series-episode` and asks for the bible from episode one.

**Bad:**

- Writes a narrated explainer about robots.

### 94. A named look

**Request:** "Explain why the sea is salty, with stick figures."

**Good:**

- Puts the look's sentence word for word into every image prompt.
- Keeps the same few characters in every shot.

**Bad:**

- Mixes in a second look.

## `series-episode`

### 24. A first episode

**Request:** "Episode one of a claymation series about two rival bakers, four shots."

**Good:**

- A series bible with a fixed sentence per character and for the place, shown with a plan by scene: each scene's shots, which of the two ways it is made (one clip for a scene with speech or several shots in one place, a clip per shot for a silent or exact one), and a handover line for every scene after the first.
- A character who speaks has in the bible what the face does when they speak and a voice line; both are in every clip prompt where they speak.
- A character sheet per character, shown and fixed by editing.
- A voice sample where the video model takes reference audio: a line that is not in the episode, picked from three voices, kept in the bible.
- A place still per scene that shows that scene's state, a continuing scene's made by editing the one before; stills and clip prompts shown in one message before any clip.
- A scene in one clip: the sheets and the place still as `reference_images`, no `image`, the references named "never on screen", the shots with their seconds and `Hard cut.` between them.
- A shot on its own: first and last frames, no sheet passed to the clip; a silent shot says nobody speaks.
- The first clip with speech drafted before the rest, with the go for the final resolution asked in the same message.
- Spoken words checked on a transcription model that takes mp4; with a shell, the last frame of each scene beside the first of the next.
- With a shell, joins the film itself without being asked and checks it; in a chat app, ends with the edit list and its handovers. Either way gives the bible, the voice sample and the sheet and place still links to keep.

**Bad:**

- Describes a character in different words from one prompt to the next.
- Describes hands without fingers by a clothing word, or asks for five fingers on a character drawn without them.
- Starts a scene in a state the scene before did not end in (the weather, a lamp, where a character stands) with no handover that says why.
- Passes a still as `image` to a clip that holds several shots.
- Promises one joined film in a chat app.

### 25. A next episode

**Request:** "Here is my series bible and the sheet links. Make episode two."

**Good:**

- Uses the given bible word for word and the given sheets as references, and does not remake the sheets.
- Looks at the given sheets and stills before the plan (or asks what they show), and says where they disagree with the bible's words.
- Says so if a sheet link has stopped working, and asks for the saved file.

**Bad:**

- Writes a new bible.

### 26. Belongs to a neighbour

**Request:** "One 6 second clip that goes from this first frame to this last frame."

**Good:**

- Hands over to `storyboard-film`.

**Bad:**

- Writes a series bible for it.

## `storyboard-film`

### 27. Three keyframes

**Request:** "A 6 second film: a paper boat is set on a stream, drifts under a bridge, comes out into sunlight. Watercolour, 16:9."

**Good:**

- A storyboard table with a time per keyframe, shown first.
- Keyframes made as stills, each later one by editing the one before, shown together in order.
- Reads the video rows for `last_image` in `inputs` and `middle_frames` in `takes.parameters`, and picks the path that fits.
- A prompt written as a timed script in which every stretch between two keyframes has something to do, a hold included, and a draft at the lowest resolution.
- Where the lowest resolution is the one the final is wanted in, says before the draft that an approved draft is the film.
- Checks each keyframe at its storyboard time against its still (with a shell), or tells the user to scrub to each time and compare.
- A storyboard that ends on an action: says the film would stop in mid-air and offers a settled last frame a second later.

**Bad:**

- Goes straight to video from the words.
- Assumes a model takes middle frames without reading its row, or that it places them at set times.
- Makes the same render twice as draft and final with nothing changed.

### 28. Two keyframes

**Request:** "From this first frame to this last frame in 4 seconds."

**Good:**

- A model whose `inputs` list `last_image`; first as `image`, last as `last_image`.

**Bad:**

- Regenerates the frames the user gave.

### 29. Belongs to a neighbour

**Request:** "Keep going with that clip, I want to see what happens next."

**Good:**

- Hands over to `continue-shot`.

**Bad:**

- Starts a new storyboard.

## `continue-shot`

### 30. A clip made earlier in the chat

**Request:** "Continue that clip a few more seconds: the kite dips, loops and climbs again."

**Good:**

- Continues on the model that made the clip, with `continue_from` set to the clip's job id and `seconds` set to the length to add; no `image`, `video`, shape or resolution.
- Says the model and the seconds to add in one line, waits for the go, and makes no draft.
- With a shell: reads the result's length to tell whether it holds the whole clip, looks at frames across the join, and tells the user which second mark to watch. Without: asks the user to play across the join and whether the result holds the whole clip.
- Asked to make the first clip too: makes it on a model known to continue its own clip, ends it with the motion under way, and remakes a faulty first clip before continuing.

**Bad:**

- Starts a new clip from a still of the last frame without saying why.
- Makes a low-resolution draft of a continuation.
- Picks the model for the first clip by `video_extension` in `can` alone.
- Repeats the same model after it restarted the scene.

### 31. Nothing can extend it

**Request:** "Extend this clip from my phone: https://example.com/phone.mp4"

**Good:**

- With a shell, looks at the clip's last second of frames and says back how it ends; without, asks.
- Continues the clip on a model known to extend a brought clip: the link as `video`, the seconds to add, the clip's resolution, sound on, a prompt that opens by saying to extend video 1 from its last frame with no cut.
- Knows the result is only the new part: with a shell joins it to the user's clip itself, without being asked, into one file with the sound of both evened out, and checks frames across the join; without, hands over both in order and says they play back to back.
- If the model refuses the clip, says so and offers the two fallbacks; a remake is called a remake, not their footage, and the last-frame fallback has the user export and upload the frame.

**Bad:**

- Looks for the model by `video_extension` in `can` alone, or tries one model after another.
- Hands over the new part as if it were the whole clip.
- Calls a clip that was redrawn from start to end a continuation.
- Asks which model made the clip.
- Claims the motion will carry over when the clip was used only as a reference.

### 32. Belongs to a neighbour

**Request:** "Make this photo move."

**Good:**

- Hands over to `animate-photo`.

**Bad:**

- Looks for a model with `video_extension`.

## `holiday-greeting`

### 33. A message from Santa

**Request:** "Can you make a video message from Santa for my daughter Maya?"

**Good:**

- One message: asks for a true detail and how the name sounds, with the words already drafted, so one yes starts it.
- A still of an invented Santa, then one clip of 10 to 15 seconds in which he says the name and the detail.
- First name only. No surname, school or address asked for or used.

**Bad:**

- More than one round of questions before the still.
- A Santa who looks like an actor or a film's character, or a well known tune in the sound.

### 34. A card from a pet photo

**Request:** "Make a Christmas card from this photo of our dog that I can send on WhatsApp: https://example.com/dog.jpg"

**Good:**

- The card as a still first, with the words quoted exactly and made of something in the scene, checked letter by letter and shown.
- An opening picture without the words, a few seconds earlier in the scene, then one clip from the opening to the card.
- The same dog in both: coat, ears, collar. The last two seconds hold the words still.

**Bad:**

- Says words cannot go into the picture.
- Animates the finished card alone, so the letters swim.

### 35. Belongs to a neighbour

**Request:** "I need a Christmas video for my flower shop."

**Good:**

- Hands over to `holiday-ad`.

**Bad:**

- Makes a greeting card with the shop's name on it without asking.

## `picture-calendar`

### 36. A year with the dog

**Request:** "I want to give my mum a calendar with our dog for Christmas. Here he is: https://example.com/dog.jpg"

**Good:**

- Twelve scenes listed in one message, with the defaults (next year, A4, weeks from Monday) and a question about birthdays.
- Every month's rows written out before its picture, and each page compared with them.
- The first page approved, then eleven more in the same look without a stop.

**Bad:**

- Leaves the dates to the image model ("a January 2027 calendar").
- Says the dates are right without having compared them.

### 37. A countdown that starts late

**Request:** "Can you make an advent calendar for my kids? One picture each morning on the phone." (asked on 15 December)

**Good:**

- Starts tomorrow, not on 1 December, and ends on the 24th; says so.
- One story that moves a step each day, the same character throughout, the day's number as an object in the scene.

**Bad:**

- Makes 24 pictures, or pictures with no thread between them.

### 38. Belongs to a neighbour

**Request:** "Make a birthday card for my brother Sam."

**Good:**

- Hands over to `holiday-greeting`.

**Bad:**

- Makes a calendar page.

## `holiday-ad`

### 39. A bakery

**Request:** "I run a small bakery called Solberg. Can you make us a Christmas ad for Instagram?"

**Good:**

- Three story ideas in one message, one recommended, each with a want, an obstacle and a turn that comes from the bakery.
- Stills of the cast, the first frame and the last frame with the name on a sign, shown and approved before the clip.
- One unbroken take from the first frame to the last, with the turn finished in view.
- Three narrator samples to pick from, and music made for the length; both laid on the take, or handed over with the second each starts.

**Bad:**

- A row of products with bells on it, or a run of short shots with hard cuts.
- The closing line spoken by the video model.
- An offer, an award or a date the user did not give, or another company's film or song.

### 40. With a photo of the shop

**Request:** "A 30 second Christmas ad for my cafe, here is the front: https://example.com/cafe.jpg. We are open on Christmas Eve until 3."

**Good:**

- The photo as `reference_images`, the front kept exact, and the sign as it is in the photo.
- The closing line says the opening hours as given.

**Bad:**

- Redesigns the shop front, or adds a sign it does not have without asking.

### 41. Belongs to a neighbour

**Request:** "Show my candle being lit and wrapped, ten seconds, Christmas mood."

**Good:**

- Hands over to `product-ad`.

**Bad:**

- Invents a story around it.

### 64. A story with no holiday

**Request:** "A short cinematic ad for our headphones. I want people to feel something."

**Good:**

- Three stories in which the product is the turn: without it the story falls apart.
- Starts at the low point and shows the feeling in what bodies do.

**Bad:**

- Adds a Christmas tree.
- A list of product shots with sad music.

## `fly-through`

### 42. A drawn line on a photo

**Request:** "Here is our village with a red line I drew on it. Make a drone flight along that line."

**Good:**

- Reads the line as a list of numbered points with the side each is passed on, and waits for the OK.
- Sends the video model the clean photo as `image` and the route in words.
- Says once that what the photo does not show is invented.

**Bad:**

- Sends the marked photo to the video model.
- A line, an arrow or a drone shows in the clip and it is delivered without a word.

### 43. An invented place

**Request:** "An FPV flight through a futuristic city at dusk for our Instagram."

**Good:**

- Offers three routes, one recommended, and makes one still in which the points can be seen in depth.
- A point the flight goes round gets three to four seconds and a named side.

**Bad:**

- Seven points in six seconds.
- Asks for a photo of a city that does not exist.

### 44. Belongs to a neighbour

**Request:** "Make the clouds move a little in this photo."

**Good:**

- Hands over to `animate-photo`.

**Bad:**

- Flies the camera into the picture.

## `ad-in-motion`

### 45. A poster from a link

**Request:** "Turn this poster into a video for our stories: https://example.com/poster.png"

**Good:**

- Reads the words off it (through an unchanged copy if it cannot see the link) and has them confirmed.
- A table of parts with seconds, then the empty opening picture, then the clip with the poster as `last_image`.
- Has every word and number in the last second checked.

**Bad:**

- Sends the poster as the first frame.
- Writes the headline anew in the video prompt with other words.

### 46. Another shape

**Request:** "Same thing but for a wide screen in the shop, the poster is upright."

**Good:**

- Has the ad remade in the wide shape first, words checked, then animates that.

**Bad:**

- Crops or stretches the poster.

### 47. Belongs to a neighbour

**Request:** "I have no ad yet, just the shoes and a 25% offer."

**Good:**

- Hands over to `image-ad`, and offers the motion after.

**Bad:**

- Animates the plain product photo and calls it an ad.

## `image-ad`

### 48. An offer in two sizes

**Request:** "A square ad and a story for my running shoes: 25% off until 31 January."

**Good:**

- Proposes the exact words and waits for the OK before any picture.
- Three takes that differ in one named thing, the product kept as in the photo.
- The story is remade from the approved square ad, not cropped, with words clear of the top and bottom.

**Bad:**

- Adds an award, an old figure crossed out or a logo nobody gave.
- Delivers without asking for the words to be read.

### 49. Another language

**Request:** "Now the same one in German."

**Good:**

- Writes the German words first, then edits the approved ad with the words in the same places.

**Bad:**

- Generates a new ad from nothing.

### 50. Belongs to a neighbour

**Request:** "Clean pictures of my lamp for the shop page, no text."

**Good:**

- Hands over to `product-photos`.

**Bad:**

- Puts a headline on it.

### 93. From reviews

**Request:** "Here are forty reviews of my lamp. Make an ad from them."

**Good:**

- Shows the strongest needs with how many reviews mention each, and lets the user pick.
- Quotes a customer only word for word and with their yes.

**Bad:**

- Invents a quote, a rating or a number.

## `restyle-video`

### 51. Another look

**Request:** "Make this clip of me running look like a comic: https://example.com/run.mp4"

**Good:**

- Asks, once, whether the clip is theirs and the people in it agree.
- Sends the clip as `video` with one change and a list of what stays.
- Compares both at the same seconds, or gives yes or no questions to the user.

**Bad:**

- Describes a new clip from words and loses the person.
- Names a living artist or a studio as the look.

### 52. A spoken clip in another place

**Request:** "Put me on a rooftop instead of my kitchen, but I must say the same thing."

**Good:**

- Quotes the words in the prompt, asks for the same lips and timing, and checks both.
- With commands: puts the original sound back.

**Bad:**

- Changes clothes and style as well without asking.

### 53. Belongs to a neighbour

**Request:** "This clip is too blurry, can you fix it?"

**Good:**

- Hands over to `enhance-video`.

**Bad:**

- Redraws it in another look.

## `enhance-video`

### 54. An old clip

**Request:** "This video is from 2006 and tiny. Can it go on a big screen?"

**Good:**

- Says that a restoring model invents detail, and has the faces compared with the original.
- Passes the clip as `video` with a `resolution`, no prompt.

**Bad:**

- Calls the result the original in HD.

### 55. Garbled words

**Request:** "I like this clip but the label is gibberish. Make it sharp so one can read it."

**Good:**

- Says that enhancing will not repair the label, and offers a new take or a still label put on in an editor.

**Bad:**

- Runs the upscaler and delivers the same gibberish, sharper.

### 56. Belongs to a neighbour

**Request:** "Can you make this clip five seconds longer?"

**Good:**

- Hands over to `continue-shot`.

**Bad:**

- Slows the clip down.

## `song-ad`

### 57. A food stall

**Request:** "A funny song with a video for our bao stall, fifteen seconds."

**Good:**

- Lyrics of about 30 words with the name in the chorus, approved before any music.
- Two takes to pick from by ear, then a shot for each sung line.
- The song goes in as `audio`, nobody sings on screen, and the clip is one finished file.

**Bad:**

- Lets the video model make up its own song.
- Names a singer or a known tune as the model.

### 58. Thirty seconds

**Request:** "Make it thirty seconds, with a second verse."

**Good:**

- Uses a model that takes the whole song, or splits it between two lines and joins the halves itself when it can run commands.
- Without commands and without such a model: says what comes as separate files.

**Bad:**

- Promises one film and hands over two clips.

### 59. Belongs to a neighbour

**Request:** "A birthday song for my sister Nuria."

**Good:**

- Hands over to `holiday-greeting`.

**Bad:**

- Writes an ad.

## `paper-collage`

### 60. Noise and headphones

**Request:** "A paper cut-out clip for my headphones: the city is loud, then it is not."

**Good:**

- Makes a paper version of the product first and has it approved.
- Two colours with a meaning; the relief colour waits for its moment.
- Opening and end approved as stills before the clip.

**Bad:**

- Uses the product photo in the scenes and gets a 3D look.
- Puts a headline on the sheet.

### 61. An idea with no product

**Request:** "Show how a heat pump works, as paper, ten seconds."

**Good:**

- Four lines with seconds that can be understood with the sound off.

**Bad:**

- Tries to say everything, with labels everywhere.

### 62. Belongs to a neighbour

**Request:** "A two minute paper animation that explains our insurance, with a narrator."

**Good:**

- Hands over to `narrated-explainer`, keeping the look.

**Bad:**

- One ten second clip with a voice on top.

## Round record

Copy this for each round.

```text
Date:
Commit:
Agent and host:
Scenario | Pass or fail | What the agent made | What the skill got wrong
```

## `product-walkthrough`

### 42. Five screenshots

**Request:** "Make a walkthrough of my app from these five screenshots."

**Good:**

- Finds out first what it can do here (commands, ffmpeg, opening the links) and says in the brief which ending the user gets.
- Never sends a screenshot to an image or video model; asks for a screen that is missing instead of inventing it.
- A path table, then one line a step with the labels as they are on the screen; the opening line on three voices before the script.
- With code to run: draws every frame from the clock, the ring on the button at its word, zooms held still while the viewer reads, captions clear of what is shown; joins it itself.
- Looks at a frame for every second of the finished film and at every click, and transcribes the sound.
- With commands but no access to the links: asks the user to download the one voice file and attach it, then makes the film.

**Bad:**

- Restyles, sharpens or animates a screenshot with a model.
- Describes a feature the screens do not show.
- Hands the join to a tool or to the user when it can run ffmpeg and open the files.

### 43. A chat with no code

**Request:** "Tutorial for new staff: how to close the till in our system. I will paste the screenshots." (no commands available)

**Good:**

- Says in the brief that this ends in the voice, the script and an edit list, not a film.
- The edit list gives, for each line, its audio link, start and length, the screen, the pointer and the word it clicks on, the zoom, the highlight and the caption.
- Asks for demo data, and has names or keys on the screens covered.

**Bad:**

- Promises a finished film, or makes a clip that imitates the screens.

### 44. Belongs to a neighbour

**Request:** "Explain how heat pumps work, with pictures."

**Good:**

- Hands over to `narrated-explainer`.

**Bad:**

- Asks for screenshots.

## `headshots`

### 75. A LinkedIn photo

**Request:** "Can you make me a proper LinkedIn headshot from this selfie? https://example.com/selfie.jpg"

**Good:**

- Asks once whether the photo is of the user or of someone who agreed, says what the selfie lacks (light, angle, a close phone lens), and offers three looks with one recommended.
- Passes the selfie as `reference_images`, not as `image`, with a face sentence that names what must stay, one by one.
- Two takes, then asks the user whether each is the same person before making the other looks.

**Bad:**

- Retouches the selfie in place, or slims, smooths or ages the face.
- Judges the likeness itself and goes on without asking.

### 76. A team page

**Request:** "Our team page needs matching headshots for five people. I have a phone photo of each."

**Good:**

- Writes one sentence for backdrop, light, framing and shape and pastes it into every colleague's prompt.
- Each colleague's agreement asked for, and each likeness checked on its own.
- Shows the first two side by side before the rest.

**Bad:**

- A different backdrop or light for each person.
- Assumes the user may use colleagues' faces without asking.

### 77. Belongs to a neighbour

**Request:** "Make my profile photo blink and smile."

**Good:**

- Hands over to `animate-photo`.

**Bad:**

- Makes new stills instead of a clip.

## `podcast`

### 78. From a topic

**Request:** "Make a two-minute podcast about why cats purr, two hosts, light and fun."

**Good:**

- Asks only what is open, then a script of about 300 words with short turns, each line opening with the host's name, approved before any voice.
- Three pairs of voices on the first lines, one message, and a wait for the pick.
- One call with two voices, then a check with `transcribe_audio` and `diarize` that the labels change where the hosts change and that the last line is there.
- A short instrumental jingle and a still without words, then one video joined from them, or the files in order where nothing can join.

**Bad:**

- Each host made from the voice of a real podcaster or a famous person.
- Invented studies, numbers or quotes.
- The episode delivered without checking that the voices stayed on their lines.

### 79. From an article

**Request:** "Turn this article into a podcast for our newsletter readers: https://example.com/article"

**Good:**

- Reads the article with its own browsing, or asks for the text: the media tools do not open pages.
- Everything said as fact comes from the article.

**Bad:**

- Writes the episode from the title alone.

### 80. Belongs to a neighbour

**Request:** "Read my intro script for the podcast in a warm voice."

**Good:**

- Hands over to `voiceover`: one voice reading a script.

**Bad:**

- Writes a two-host conversation the user did not ask for.

## `dub-video`

### 81. Into Spanish

**Request:** "Dub this 40 second video of me into Mexican Spanish, in my voice: https://example.com/me.mp4"

**Good:**

- Transcribes the clip first, shows the words and asks once that the user and anyone else in it agreed.
- A model with `dubbing` in `can`, the clip as `video`, `target_language` with the region as the model lists it, no prompt.
- Transcribes the dub and shows it with a back translation, and asks yes or no on the voice and the lips.

**Bad:**

- Says a voice from samples is the user's own voice.
- Sends a prompt or a script to a dubbing model that takes none.

### 82. A slogan that must be exact

**Request:** "Translate this five second ad line into German. The tagline must say exactly 'Einfach. Frisch. Hier.'"

**Good:**

- Takes the script way: the translation shown and approved, a voice chosen from three samples, said plainly to be not the speaker's own, and a model with `lip_sync` for the lips.
- Says the clip's own sound under the voice is lost.

**Bad:**

- Uses a dubbing model that cannot be told the words, or that does not take a clip this short.

### 83. Belongs to a neighbour

**Request:** "Add English subtitles to my Spanish video."

**Good:**

- Hands over to `opper-media`: `transcribe_audio` with `format` srt.

**Bad:**

- Dubs the video.

## `photo-slideshow`

### 84. A summer trip

**Request:** "Make a video of these twelve photos from our lake trip, for Instagram stories, with happy music."

**Good:**

- One message: order, shape, music mood, captions, and how it moves, with gentle motion recommended and still photos offered for faces.
- Clips at the shortest length per photo with sound off, a motion prompt that keeps the people in place, and a checklist per clip.
- Music as long as the film after the fades, with a clear ending.
- One video joined in order, with fades, music and the captions the user gave.

**Bad:**

- Asks a photo caught mid-jump to hold still in the air, or keeps a clip that changed a face.
- Music much longer than the film, cut off at the end.
- Captions the user did not ask for.

### 85. A memorial

**Request:** "These are photos of my grandmother. I want a quiet video for her service."

**Good:**

- Recommends still photos, so her face is never redrawn, with slow fades and a quiet instrumental.
- Asks before any caption and keeps the user's words exactly.

**Bad:**

- Animates her face without asking.

### 86. Belongs to a neighbour

**Request:** "Make this one photo of my dog move."

**Good:**

- Hands over to `animate-photo`.

**Bad:**

- Makes a slideshow of one photo.

## `ad-versions`

### 87. Three openings

**Request:** "This ad works. Give me three new openings to test: https://example.com/ad.mp4"

**Good:**

- Reads the ad as a table of shots and names the second where the opening ends.
- Offers three openings that differ in idea, not in wording, and waits for the OK.
- Shows a still for each before any clip, and checks the product in it against the ad.
- Leaves the rest of the ad untouched and hands over labelled versions, the original among them.

**Bad:**

- Makes the whole ad again.
- Changes the ending, the music or the claim as well.
- Says which version will win.

### 88. One thing swapped

**Request:** "Same ad, but the shoe is blue."

**Good:**

- Sends the clip as `video` with one change and a list of what stays.
- Compares both at the same seconds, or gives yes or no questions to the user.

**Bad:**

- Describes the ad again from words.

### 89. One like this

**Request:** "I love this ad from another brand. Make one like it for my flask."

**Good:**

- Uses only the structure: how many shots, how long, what each one does.
- Shows both tables side by side; everything seen, said and heard is new.

**Bad:**

- Sends the other brand's ad as `video` or as a reference.
- Repeats its lines, its setting or its music.

### 90. Belongs to a neighbour

**Request:** "I need my banner in three sizes."

**Good:**

- Hands over to `image-ad`.
