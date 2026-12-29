-- Every user-facing string that is not content. Both UIs read these so the wording never drifts.
local _, ns = ...
ns = ns or {}

local Strings = {
  appName = "Raid Playbook",
  allRaids = "« All raids",
  pickRaidTitle = "Pick a raid",
  pickRaidBody = "Choose a raid on the left, then a boss. Filter notes by role with the tabs above each strategy.",
  noRaids = "No raids yet.",
  noRaidsBody = "Strategies will appear here once they are added.",
  noNotesForRole = "Nothing specific for this role on this boss. Check the All tab.",
  noCallsForLead = "No raid lead calls for this boss yet. Check the All tab.",
  minimapHint = "Click to open. Drag to move.", -- addon only: minimap button tooltip
  -- Web only: the page description and link preview text when the site is shared.
  siteDescription = "<stay inside>'s raid playbook. Available on the web and as a WoW Forever addon.",
  addonScreenshotAlt = "The Raid Playbook addon window in game, showing Bandalar's strategy with a positioning "
    .. "diagram and a spell tooltip", -- web only: install page
  consumesTitle = "Helpful consumes", -- box at the top right of a boss with `consumes`
  raidTag = "Raid", -- label on notes for everyone
  positioningTag = "Positioning", -- label on notes with a diagram
  installAddon = "Install as addon", -- web only: title bar link to the install page
  sourceCode = "Access the source code on GitHub", -- web only: footer link to the repository
  broughtBy = "Brought to you by <stay inside>", -- web only: home page credit above the guild photo
  guildPhotoAlt = "Raid Playbook: the <stay inside> guild crest beside the title, over the raid at Onyxia's body",
  joinUs = "Join us on PvP Horde", -- web only: below the guild photo
}

ns.Strings = Strings
return Strings
