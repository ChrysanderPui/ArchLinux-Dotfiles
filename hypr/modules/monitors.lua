------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "1",
})

-- Workspaces 1-5
hl.workspace_rule({ workspace = "1", monitor = "DP-1", persistent = true})
hl.workspace_rule({ workspace = "2", monitor = "DP-1", persistent = true})
hl.workspace_rule({ workspace = "3", monitor = "DP-1", persistent = true})
hl.workspace_rule({ workspace = "4", monitor = "DP-1", persistent = true})
hl.workspace_rule({ workspace = "5", monitor = "DP-1", persistent = true})