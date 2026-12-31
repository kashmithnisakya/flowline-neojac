---
paths:
  - "components/**"
  - "pages/**"
  - "styles/**"
---

# UI rules

What Flowline's screens have to keep. Each rule came out of the December 2026
UI audit (#68) or one of its fixes, and carries the issue that taught it; an
`R` number is an item of the later polish audit (R1 to R24, one PR). For a
whole UI change (measure, build, verify, gate, pictures) use the `ui-change`
skill. The tokens, the component rules and the Jac and Tailwind traps are in
`CLAUDE.md` and are not repeated here.

When a mockup and a rule disagree, the rule wins and the PR says so.

## Tell the truth

- **Every state is drawn**: first load, empty, nothing matches the filter,
  failed, stale. Test with the awkward data too: a task waiting on review, a
  blocked task, a task on a step anyone holds (no role), a very long title, no
  task at all, a second project (#69).
- **A failure says which kind it was** and offers an action that can work
  (`failureOf`, `LoadFailed`). One sentence for every failure is wrong for
  most of them (#70).
- **A refusal shows beside what caused it** and goes once that changes. In a
  dialog of steps it opens the step it is about, above its fields so that it is
  on screen, never a toast over another step (#141). A form that wrote nothing
  stays open and says why: a name that is taken is named (#36).
- **A number carries its noun, and two numbers for one thing agree**: "16
  open", "4 of 8 roles own a step", a checklist count beside its ring
  (`ChecklistCount`) (#72, #78).
- **A count beside a choice is what choosing it leaves.** Count a facet's
  values among the rows every other filter passes, from the rows on screen
  (`tally`, `rowHas`), so the number and the list after the pick agree (#93).
- **A trend is drawn from history the server keeps**: its direction in words
  beside a neutral line. A figure with no history (Overdue) says a fact it
  does have, never a line made up for it, and a workspace in its first week
  says so once, in the Overview's subtitle, and a chart starts at its first week
  with data (#84, R7).
- **A page leads with what it found.** The Overview opens on one sentence of
  what needs a person (`Headline`), with the alarm in red, before the figures
  that back it (R17).
- **Steps have one order, the board's**: the canvas left to right, a tie by
  `sort_order` (`columnKeys`). Groups and every "step 3 of 8" follow it; only
  the lanes view and the phone's step list follow the arrows (#19, #41). The
  flow line's Flow view draws that order on one line, and a side step (in from
  and back to one host) hangs under its host (R18).
- **Nothing ships as a stand-in**: no bracketed placeholder, no link to a page
  that does not exist, no copy for what is not built (#71).
- **An empty start offers real next steps.** A fresh chat offers three
  questions it can answer, beside the box they fill (#273); a pick fills the
  composer and sends nothing (`ChatLog`, R22). A placeholder under written text reads as
  content, so it shows only while the field is empty (R14).

## Use the room

- **Facts sit within a glance of what they describe.** Cap a text column and
  let the spare room trail the row (`--row-title`); never stretch one column
  across a wide screen (#73).
- **A column or control that cannot have a value stays away**, and its grid
  track goes with it. Decide from every loaded row, not the filtered ones, so
  a filter never makes it come and go (#74).
- **An empty group is its header alone**: the header a group with rows has,
  with a count of 0, no chevron and nothing under it, so a board reads as
  steps and not as sentences (#211; #76 had folded it to a sentence). An
  empty page leads with one invitation (`FirstTask`) (#76).
- **A short one-job form is one card in the middle of the page.** Centre it
  both ways from sm up (at the top of a phone, where the keyboard takes the
  bottom half), size it to what goes in it (sign-in is 440 px), and say in
  the card what the answers make, from real data, never sample text: setup
  draws the flow line it will make beside its two fields, in one 840 px card,
  and under them on a phone (`SetupCard`) (#83, #191, #270). A form that edits
  what exists shows only once that was read: a failed read says so (#270). Sign-in is one card
  too, with what happens to the address in one line under its button, and its
  picture says what Flowline gives, seven steps it sets, never "draw your own"
  (#192, R8).
- **A detail view does not cover the list it came from.** Dock it where there
  is room; where there is not, cover the whole list behind a scrim (#75).
- **Text from outside never widens what holds it.** A `grid` with no columns
  grows to its longest word, so a list of messages, titles or paths is
  `grid-cols-1`, and a message scrolls inside itself when it carries a table
  (#140).
- **Answer the room the component has, not the window.** The chat and the task pane
  both take width from `<main>`, so use a container query or measure `<main>`
  (#74, #75).
- **Draw a picture of the product for the width it is shown at.** Scaled down
  to fit, a desktop board's text is under 12 px: below md the landing page
  draws a phone's board at the board's own sizes (`PhoneShot`, #85).
- **Fit a view to its content** before drawing a fixed grid of mostly empty
  cells, and offer fixed sizes beside the fit. One stray value must not stretch
  it: leave the outlier out and say how many there are (#79).
- **Under 640 px a timeline is a list.** A grid of weeks leaves a phone a dozen
  letters of a title beside a bar too short to read. Run the weeks down the
  page, list each task once, in the week it ends, under its whole title, and
  keep the grid's controls meaning what they mean there (`RoadmapAgenda`)
  (#100).
- **A shape too small for its words shows none.** A few letters of a name say
  less than a face; the words go in the tooltip and the spoken label (#79). A
  roadmap bar that has room carries its title, and one that has not sets it
  beside the bar, on the row (`barFit`, R15).
- **Cards in a row end together.** A card beside a taller one fills the row
  (`Panel` `fill`), so their bottoms line up (R17).
- **A diagram's text never zooms under 12 px.** A line wider than its frame
  pans sideways and fades its cut side (`.line-fade`) instead of shrinking
  (#102, R18).
- **A view that fits itself fits again when its frame changes.** The chat and a
  docked panel resize a frame with no window resize, so watch the frame, not
  the window (#80).

## Say it once, quietly

- **One fact, one place on a screen.** When two elements show the same name
  and count, one gets another job or goes. The step line navigates and shows
  load; the step headers went quiet (#76, #77). A step's owner is said once, in
  its group's header (`data-step-owner`), so a board row has no Role column
  (R3), and the toolbar has no "N open, M done" line beside the counts the step
  line already shows (R12).
- **A label on a diagram is one fact, on the thing it names.** What else there
  is to say waits in a card that opens on hover, on focus and on a tap (#80).
- **A per-row action waits.** From lg up it shows on hover, on keyboard focus
  and while its menu is open, and always where the pointer cannot hover
  (`.row-move`). Hide it by opacity, so its room stays and nothing moves (#78).
  Below lg a row is swiped left for Move and Done and held for the step menu
  (`RowShell`, `RowSwipe`), so the arrow takes no room there: it stays in the
  page, clipped to a pixel, as the menu's anchor and the screen reader's button
  (R21).
- **An empty value is a quiet shape with a label**, not a word in a column of
  pictures (#78). A step anyone holds says "Anyone" in its header, never a
  chip on each row (#194, R3).
- **An action is a menu item, not a chip among fields.** The task sheet's
  Change project is in its ••• menu (R14).
- **What a person cannot change says so in words, not a box.** "Set by
  Flowline" is a lock and plain text (`SetByFlowline`), never a chip that reads
  as a button (R9).
- **Save shows only when there is something to save**: the task sheet's foot
  and a skill file's Save and Discard appear once a word differs (R14, #222).
  A long text half written is kept while another page is open, and its row says
  Unsaved. A setting in Settings saves as it is left, with no Save button, as iOS
  Settings does (`AiLimitRow`, R13).
- **A switch sits on its row's trailing edge, under one sentence.** A switch
  that cannot turn on is described by the notice that says why
  (`aria-describedby`), never a hidden copy of it (R5). Something that is
  always on has no switch: one bar says that it runs or the one reason it does
  not, with the button that puts it right, and nothing else on the page repeats
  the reason (#222).
- **What a person agrees to is said beside the control that agrees**, not in a
  dialog after it: what a key costs and who sees what are over the key's field
  (`StartCard`, `AiKeyRow`, #222).
- **What applies to every row is said once, over the rows.** Every step has an
  agent, so no step, header or tab wears a chip for one (#222).
- **The account is a menu, not a card.** The workspace's name at the sidebar's
  top opens the workspace menu: the email whole inside it, Settings, Appearance
  and Sign out (`WorkspaceMenu`, R11).
- **A field that writes the task's own words draws no box.** The sheet's title
  and notes are borderless and grow with their text (`GrowText`); focus shows the
  caret, and written notes show as Markdown until focused (R14).
- **A time in a history reads in words** ("Yesterday, 4:10 PM"), with the exact
  time in its tooltip (`TravelLog`, R14).
- **Chrome is the page's own colour over a hairline**: no filled bands, washes
  or tinted headers (#76). A pinned bar, the sidebar, a popover and a menu are a
  material: their own colour at 72% with a blur (`.material`,
  `.material-sidebar`), so the rows that pass under them show through (R19). With no fill, type and indent set a group apart:
  a step header names its step as a section title (17 px) over 13 px rows,
  and the rows sit indented under the step's icon, not the chevron (#214).
- **Colour is information.** A step's colour shows on its 14 px icon only, the
  accent on the logo, checked controls and the focus halo only, and dashed teal
  means AI only (#90, R1). The primary button is ink (`--action`, inverted in
  the dark theme), one in a view (#92). A new bar, ring or track is neutral,
  even where a mockup colours it (#77, #78).
- **Red means late, blocked or destructive, and never alone.** High priority is
  ink. A late date carries the clock mark (`ClockIcon`) beside its words, on the
  board, the sheet, the Overview, the roadmap and the flow line's panel, and the
  roadmap's Today is an ink pill (R1).
- **A field shows focus as a halo.** 3 px of `--focus-halo` outside it, its
  border unchanged, so focus never reads as an error (`.field-halo` for a field
  made by hand). A button keeps the outline ring (R2).
- **A dashed edge is AI's alone**: the AI mark, `.ai-chip`, `.ai-card` and a
  surface AI drew or is working on. What a person must set up is a solid note
  with the warning hairline (`surface border-warning/60`), a status that needs
  setup a solid chip with the same hairline, an empty field a quiet "+ Field"
  with no edge, and a picked card a solid dark edge (#90). The flow line's
  send-backs and loops are solid, lighter lines (R10), and the sign-in picture
  draws no dashed segment (R8).

## Keep people placed

- **What a person steers by stays on screen**, marks where they are
  (`aria-current`) and takes them there on a click (#77).
- **Choices made together stay open together.** A filter's facets sit side
  by side in one panel that stays open between picks; a menu that closes on
  each pick makes every facet a trip (#93).
- **A jump lands flush under what is pinned.** The target's
  `scroll-margin-top` is the height of the pinned bars, so a new pinned bar is
  added to it (`StepDrop`, `RoadmapGroup`) (#77). A pinned bar's height is a
  token that the bar and every offset under it read (`--line-h`, `--heads-h`),
  never a number repeated in a class: the board's step header sat 2 px under its
  column heads after their text changed size (#86).
- **What changes place is seen going there.** A moved row travels from where
  it was to where it lands; where it cannot be seen landing, a copy leaves
  toward its step and the step flashes in the line bar (`lib/motion`). Take the
  time and the curve from the motion tokens (`--motion-*`, `--ease-*`), never a
  new number, and retime nothing else in passing (#94).
- **A layer arrives from where it lives.** A dialog grows from 97% and a menu
  from 96% and 4 px toward its trigger, on `--motion-menu`; a sheet slides in from
  its edge on `--motion-sheet` and `--ease-sheet`; every one leaves on
  `--motion-menu` and `--ease-accelerate`. The stylesheet's rules time them, so
  a component sets no `animation-duration` of its own (R16).
- **Opening a task carries its title.** The row's title flies onto the sheet's
  as the sheet arrives (`flyTitle` in `lib/motion`, from the board's
  `showTask`), so a new way to open a task goes through `showTask` (R20).
- **A count that changes says so.** A step's count in the line and in its
  header is keyed on its value and fades in (`.count-in`) (R16).
- **Pinned bars are a budget.** Above the board's rows 106 px is pinned from lg
  up, and 104 px below it: the phone's header (48), the step strip (20) and the
  header of the step in view (36). Two pinned bars never say the same thing: the
  strip shows where, the step's header says which (#77, #99).
- **A page's tools have a row of their own.** The board's Filter, saved sets,
  Display and search sit in `ProjectHead` (`tools`) on a row under its tabs, New
  task and Chat at every width, so they never move when the chat or the task
  pane docks (#291 item 6, which replaced R12's shared row). Below md they stay
  behind the phone's filter icon (#99).
- **On a phone a page's h1 is its large title** (34 px), and the phone bar's
  title shows only once that h1 has scrolled under the bar (`PhoneHeader`,
  `data-folded`). A page has one h1 (R6).
- **A pinned column is pinned where it already sits.** Its sticky `top` is the
  offset its container gives it. A larger one slides it down beside anything
  taller than itself, and only there: the old Workspace page's rail sat at y 14
  beside a short section and y 24 beside a long one (#81).
- **Settings is one window over the page you are on** (R13). Opening it changes
  no address, only the chosen section is mounted, and the window keeps one size,
  its nav and its section's title in place across sections. An old address
  (`/workspace?tab=`) opens it on that section, and a link to one opens the
  window rather than the page under it (`settingsLink`). A section's help is one
  line with 5% of its 632 px to spare: Linux draws text a little wider, and the
  Roles line that fit by 1.4 px on a Mac wrapped on CI and moved the group (#220).
- **On a phone the work starts above y 160** (390 x 844, the board's first task).
  A control nobody has asked for waits behind an icon, and the icon says when it
  is doing something: a closed filter row that hides tasks shows its count (#99).
- **A strip that overflows scrolls itself sideways**, never the page (#77).
- **A strip that scrolls sideways says so.** It is a `.scroll-strip` watched by
  `lib/strip`: the side with more fades over 24 px, it rests on an item, and
  the marked item and the keyboard's focus stay clear of the fade. A cut item
  with no fade reads as the end of the list (#102).
- **Nothing moves under the pointer.** A hover, a chip that changes width or a
  section switch must not shift the layout (#10, #78, #81).

## Stay on one scale

- **Add no new size.** Use a type size, spacing step, control height and
  radius already on the scale (`scale.md` in the `ui-change` skill).
- **Gap and padding step by 4, 8, 12, 16, 24, 32 and 48 px** (#87): `gap-1`,
  `2`, `3`, `4`, `6`, `8`, `12` and the same for `p*`. 4 is an icon to its
  label, 8 between controls, 12 inside a row, 16 a card's padding, 24 a page's
  gutter, 32 between sections, 48 around an empty state. The sources still hold
  6, 10 and 20: `tests/smoke/scale_check.py` counts them and fails when the count
  goes above `SPACE_BASELINE`, so write none new, and lower the number when you
  fold some. 2 px is for an inset inside a control only.
- **Type is six sizes, named by role** (#86): `text-meta`, `text-ui`,
  `text-reading`, `text-section`, `text-page`, `text-display`. Display is for
  the visitor's pages, sign-in and setup, the Overview's figures (R17) and a
  page's h1 below lg (R6). Pick by what the text is, not by the nearest number: a caption, a column head or a row's
  second line is meta; a row, a control's label and a field are ui; an empty
  state and a description on a page are reading; a card or panel title is
  section. A bracket size or a Tailwind size name fails
  `tests/smoke/scale_check.py`. A role brings its line height, so write a
  `leading-*` only where the text must differ.
- **A control that draws a box is 28, 32 or 40 px tall from lg up** (#88):
  `h-7` in a toolbar, a navigation list, a chip that opens a picker and a
  segmented control (its track; the segments inside are `h-6`), `h-8` for
  everything else and for the project's tabs, whose 28 px segments sit inside
  2 px of a 32 px well with the chosen one a card on a hairline, no shadow
  (R12), `h-10` on the pages with one job (sign-in, setup, the landing
  page's call to action). No `h-[26px]`, `h-[30px]`, `h-9` or `size="lg"` on a
  control, and none drawn 44 px or more from lg up: below lg a press answers
  for 44 through `--tap` (#96) whatever is drawn. A row, a header bar, a card of
  two lines and a calendar's day are not controls. The gate measures it
  (`control_heights_once`); a class cannot tell a row from a control, so
  `scale_check.py` does not.
- **A dropdown is the registry `Select`, never the browser's `<select>`** (#91):
  the browser's own is drawn unlike every other menu and differs by engine. A
  Radix item cannot hold the value "", so a real blank choice rides on a
  stand-in value inside one wrapper (`components/agents/PickMenu`).
- **Nothing renders under 12 px, labels are sentence case, and only floating
  layers cast a shadow**, the one layered `--shadow-float` (R16).
- **Nothing floats over a page's content** but a dialog, a sheet, a menu or a
  toast. A page-wide action is the last item of the page's header, at its top
  right: the chat's button floated in the bottom-right corner over the rows
  until #216.
- **One surface per role**: canvas for the page, one card surface, the well
  for table heads and selected rows (#89). A card is `bg-card` or `.surface`,
  which is `--bg-elevated`; `bg-bg-surface` and `bg-muted` are the well's and
  never fill a card, a panel or a dialog.

## Work for every hand and eye

- **Anything a mouse can do, the keyboard can.** A control that appears on
  hover appears on focus, focus goes back where it came from when a menu or
  dialog closes, and a row's shortcut works on the focused row (#78).
- **A key the app answers has a row in `KEY_ROWS`** (`lib/keys`), the list `?`
  shows, and the control it stands for names it in its tooltip through
  `keyHint`, so a key is named one way and for this machine (#95, #34). A key
  on its own waits while a field has focus (`typingIn`).
- **A control that goes dead while it holds the focus stays focusable**
  (`aria-disabled`, and its handler checks). `disabled` drops the focus to the
  page in every engine, so the next Tab leaves the panel (#93).
- **Below lg, design for a thumb**: no hover-only affordance, a row shape that
  does not change with its text (#101), and a 44 px target for every control
  (#96). `styles/global.css` gives a button, a link and a summary that target
  with an unseen `::after`, so what is drawn keeps its size; a field and a menu
  row grow instead (a native `select` by `height`: Safari ignores its
  `min-height`). Three things break it, and the gate finds them:
  - Two targets closer than 44 px from middle to middle share the room. Give
    the group `max-lg:gap-y-4` or the row `max-lg:min-h-11`.
  - A control that clips itself (`truncate`, `line-clamp`) clips its target.
    Put the clipping on a span inside it.
  - A textarea is not one of the fields the stylesheet grows, so one that can
    be a line tall carries `max-lg:min-h-11` (the sheet's title, R14).
  - A layer that is not drawn still covers a target: a hidden title next to a
    link takes `pointer-events: none` (`.phone-title`, R6).
  - A pinned bar or the edge of a scrolling box covers the target.
- **An unseen target never covers another control's words.** A small control
  under a title takes its 44 px downwards, over padding, not up over the title
  (`[data-row-facts] button`) (#101).
- **Every control has a name of its own** (#98), and no control sits inside
  another control. A clickable row is a list item: its title is the button,
  its other actions are siblings named for the row, and the rest of it only
  takes the mouse (`RowShell`) (#97).
- **A button that Tab must reach in a list carries `tabIndex={0}`**: Safari's
  Tab skips a native button without one (#97).
- **A control that saves stays enabled while it saves**: a disabled control
  drops the keyboard's focus to the page. It shows what was asked for and
  ignores a second press. A dialog opened from state has no trigger, so what
  opened it takes focus back in `onCloseAutoFocus` (#82).
- **Text is 4.5:1 and a meaningful shape 3:1 on every surface it can sit on**,
  hovered and selected rows included, in both themes. Measure it; do not
  assume (#78).
- **Motion stops under reduced motion.** The stylesheet's rule stops CSS
  transitions and animations only: one started from script (`Element.animate`)
  asks `prefers-reduced-motion` itself (#94).

A rule that a fix teaches is added here with its issue number, not to
`CLAUDE.md`.
