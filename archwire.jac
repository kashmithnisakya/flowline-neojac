graph layers {
    """What both sides share: the data graph's types and the fixed lists."""
    layer shared { models | constants; }

    """The server: the walkers that are the API, and the coding runs they start."""
    layer api {
        """What every service stands on: shared helpers, the shared index, the log,
        the GitHub client and the registries."""
        layer groundwork {
            services.util
                | services.sharedindex
                | services.log.log
                | services.tasks.history
                | services.github.util
                | services.github.merge
                | services.agents.metrics
                | services.agents.lineup
                | services.filters.filters
                | services.roster.roster;
        }

        """Who may run and on what: model keys, each role's agent, the sandbox host,
        the run queue and its tokens."""
        layer agentsetup {
            services.agents.sandbox
                | services.agents.keys
                | services.agents.crew
                | services.mcp.tokens
                | services.agents.runtokens
                | services.agents.runs;
        }

        services.tasks.tasks;

        """What a run's result does on GitHub: comments, labels and merges, the pull
        request, and the verdict's move."""
        layer delivery {
            services.agents.outbox | services.agents.pulls | services.agents.verdicts;
        }

        """The GitHub sync: the poll, the webhook's queue and its drain, and the
        GitHub page's walkers."""
        layer sync {
            services.github.github | services.github.events | services.github.schedule;
        }

        """The walkers pages read and write: the workspace, board, flow line,
        roadmap, Overview and projects."""
        layer views {
            services.workspace.workspace
                | services.board.board
                | services.flowlines.flowlines
                | services.roadmap.roadmap
                | services.insights.insights
                | services.projects.projects;
        }

        """The lanes that run agents: the runs and their events, the coding lane and
        the chat."""
        layer lanes {
            services.agents.agents
                | services.agents.events
                | services.agents.coding
                | services.agents.chat;
        }

        """The doors from outside: the MCP server and its tools, and the run API a
        sandbox calls."""
        layer doors {
            services.mcp.tools | services.mcp.server | services.agents.runapi;
        }
    }

    """The browser: pages, the components they are made of, and the client's helpers."""
    layer site {
        """The client's helpers: the session, the cached workspace, the run helpers
        and the calendar rules."""
        layer client {
            """Helpers that read nothing else of the client: running work, dates,
            failures, keys, motion and theme."""
            layer basics {
                lib.run
                    | lib.utils
                    | lib.dates
                    | lib.failure
                    | lib.keys
                    | lib.motion
                    | lib.strip
                    | lib.theme
                    | lib.settings
                    | lib.signup;
            }

            """What the client keeps: the session, the cached workspace, the project,
            runs, agents, chat and filters."""
            layer clientstate {
                lib.auth
                    | lib.project
                    | lib.workspace
                    | lib.runs
                    | lib.agents
                    | lib.chat
                    | lib.session
                    | lib.filters
                    | lib.facets
                    | lib.guide;
            }

            lib.setup | lib.ready | lib.repos;
        }

        """What every area draws with: the registry primitives, glyphs, the shared
        parts, the step line and the palette."""
        layer kit {
            """The jac-shadcn registry primitives, imported and never edited."""
            layer ui {
                """The registry's controls: buttons, fields, labels, switches and the
                toaster."""
                layer controls {
                    components.ui.button
                        | components.ui.checkbox
                        | components.ui.input
                        | components.ui.label
                        | components.ui.select
                        | components.ui.switch
                        | components.ui.textarea
                        | components.ui.badge
                        | components.ui.separator
                        | components.ui.toaster;
                }

                """The registry's surfaces: cards, dialogs, menus, popovers, sheets,
                skeletons, tables and tabs."""
                layer surfaces {
                    components.ui.card
                        | components.ui.dialog
                        | components.ui.dropdown_menu
                        | components.ui.popover
                        | components.ui.sheet
                        | components.ui.skeleton
                        | components.ui.table
                        | components.ui.tabs;
                }
            }

            """Small marks: glyphs and icons, the AI mark, a step's badge and name,
            priority, progress and a project's dot."""
            layer marks {
                components.common.glyphs
                    | components.common.Chevron
                    | components.common.AiMark
                    | components.common.KindGlyph
                    | components.common.StepBadge
                    | components.common.StepName
                    | components.common.PriorityIcon
                    | components.common.ProgressRing
                    | components.common.ProjectDot
                    | components.workspace.icons;
            }

            """Shared parts: loading and failure states, Markdown, the date picker, a
            confirm dialog and a growing field."""
            layer parts {
                components.common.Busy
                    | components.common.ErrorNote
                    | components.common.LoadFailed
                    | components.common.Markdown
                    | components.common.Reveal
                    | components.common.SetByFlowline
                    | components.common.DatePicker
                    | components.workspace.ConfirmDialog
                    | components.workspace.RowActions
                    | components.board.sheet.GrowText;
            }

            """A titled group of settings on a page, and the tick a done item
            carries."""
            layer groupparts {
                components.common.SettingsGroup | components.common.Tick;
            }

            """The step line under a project page's header, and the phone's step
            strip."""
            layer stepline {
                components.common.LineBar
                    | components.common.LineStep
                    | components.common.StepStrip
                    | components.common.StepPick;
            }

            components.common.CommandPalette;
        }

        """The board: its rows, columns and filters, the task sheet, the new task
        dialog and a run's card."""
        layer board {
            """A board row and the step group it sits in."""
            layer rows {
                """What a row shows: its title, cells, meta line and chips, and its
                move and swipe."""
                layer cells {
                    components.board.TaskCells
                        | components.board.TaskMetaLine
                        | components.board.TaskTitle
                        | components.board.AiChip
                        | components.board.GitHubChip
                        | components.board.taskFacts
                        | components.board.MoveMenu
                        | components.board.RowMove
                        | components.board.swipeMath
                        | components.board.RowSwipe;
                }

                """A step's group on the board: its header and drop target, and the
                rows under it."""
                layer groups {
                    components.board.RowShell
                        | components.board.StepDrop
                        | components.board.TaskLine
                        | components.board.StepHeader
                        | components.board.StepHeadName
                        | components.board.StepAdd
                        | components.board.StepGroup;
                }
            }

            """The board's column heads, their widths and handles, and the Display
            menu."""
            layer columns {
                components.board.ColumnGuide
                    | components.board.ColumnHandle
                    | components.board.ColumnHeads
                    | components.board.columnWidths
                    | components.board.DisplayMenu;
            }

            """The board's filters: the bar, the popover and sheet, the facets,
            search and saved filter sets."""
            layer filters {
                components.board.FilterBar
                    | components.board.FilterMenu
                    | components.board.FilterPanel
                    | components.board.FilterSheet
                    | components.board.FacetList
                    | components.board.FacetRow
                    | components.board.BoardSearch
                    | components.common.FilterSets;
            }

            """A task's agent runs in the sheet: each run's card, its ask, and its
            plan and steps."""
            layer runs {
                """A coding run's panel: its facts, plan and steps."""
                layer steps {
                    components.board.run.RunStep
                        | components.board.run.RunSteps
                        | components.board.run.ToolGlyph
                        | components.board.run.RunPlan
                        | components.board.run.RunFacts
                        | components.board.run.RunPanel;
                }

                """A coding run's card: its head, actions, ask and diff, and its
                verdict."""
                layer card {
                    components.board.run.AskCard
                        | components.board.run.AskDiff
                        | components.board.run.CodingRun
                        | components.board.run.RunActions
                        | components.board.run.RunVerdict;
                }

                components.board.AgentRunRow | components.board.AgentRuns;
            }

            """The task sheet: its head, properties, notes, checklist, travel log and
            footer."""
            layer sheet {
                """The task sheet's parts: its head, rows of properties, notes,
                family, footer and delete."""
                layer sheetparts {
                    components.board.sheet.PropRow
                        | components.board.sheet.AddFields
                        | components.board.sheet.LinkRow
                        | components.board.sheet.IssueMaker
                        | components.board.sheet.SheetFamily
                        | components.board.sheet.SheetFooter
                        | components.board.sheet.SheetNotes
                        | components.board.sheet.SheetHead
                        | components.board.sheet.DeleteTaskDialog;
                }

                """A task's checklist: its rows and the row that adds one."""
                layer checklist {
                    components.board.Checklist
                        | components.board.ChecklistAdd
                        | components.board.ChecklistRow;
                }

                components.board.TravelLog | components.board.TaskDialog;
            }

            """The new task dialog, its chips and its more fields."""
            layer newtask {
                components.board.NewTaskDialog
                    | components.board.sheet.NewTaskChips
                    | components.board.sheet.NewTaskMore;
            }

            """What the board draws around its rows: actions, empty states, its
            skeleton, older Done, the move dialog."""
            layer boardpage {
                components.board.BoardActions
                    | components.board.BoardSkeleton
                    | components.board.FilteredEmpty
                    | components.board.FirstTask
                    | components.board.NoFlowLine
                    | components.board.OlderDone
                    | components.board.MoveDialog;
            }
        }

        """The flow line and the roadmap."""
        layer plan {
            """The flow line page: the canvas, the line, a step's panel, the step
            list and the toolbar."""
            layer flowlines {
                """The flow line's rules and numbers: step kinds, geometry, lanes,
                the line's plan and units."""
                layer flowbase {
                    components.flowlines.kinds
                        | components.flowlines.geometry
                        | components.flowlines.lanes
                        | components.flowlines.measure
                        | components.flowlines.lineplan
                        | components.flowlines.lineunits
                        | components.flowlines.controls;
                }

                """The flow line's canvas: step nodes, the edges and their chips, and
                the lane labels."""
                layer canvas {
                    components.flowlines.FlowCanvas
                        | components.flowlines.EdgeChip
                        | components.flowlines.EdgeFacts
                        | components.flowlines.LaneLabels
                        | components.flowlines.StepNode
                        | components.flowlines.NodeMeta
                        | components.flowlines.NodeTitles;
                }

                """The flow line drawn as one line: its stations and wires."""
                layer linestation {
                    components.flowlines.FlowLine
                        | components.flowlines.LineWires
                        | components.flowlines.Station
                        | components.flowlines.StationMark;
                }

                """A step's panel and the step list: its facts, AI card, tasks and
                counts."""
                layer steppanel {
                    components.flowlines.StepTasksPanel
                        | components.flowlines.StepAiCard
                        | components.flowlines.StepFacts
                        | components.flowlines.StepSheetHead
                        | components.flowlines.StepTaskList
                        | components.flowlines.StepTaskRow
                        | components.flowlines.StepList
                        | components.flowlines.StepListRow
                        | components.flowlines.CountChip;
                }

                """What the flow line page draws around it: toolbar, view switches,
                zoom, key, facts and states."""
                layer flowpage {
                    components.flowlines.FlowToolbar
                        | components.flowlines.ViewSwitches
                        | components.flowlines.ZoomControls
                        | components.flowlines.FlowKey
                        | components.flowlines.FlowFacts
                        | components.flowlines.FlowSkeleton
                        | components.flowlines.EmptyFlowLine;
                }
            }

            """The roadmap: its timeline, the phone's agenda by week, and the page's
            toolbar and notes."""
            layer roadmap {
                """The roadmap's timeline: its axis, groups, rows and bars, today,
                and the span and fit rules."""
                layer timeline {
                    components.roadmap.Timeline
                        | components.roadmap.RoadmapAxis
                        | components.roadmap.RoadmapBar
                        | components.roadmap.RoadmapGroup
                        | components.roadmap.RoadmapRow
                        | components.roadmap.RoadmapSkeleton
                        | components.roadmap.TodayMark
                        | components.roadmap.LabelCell
                        | components.roadmap.barFit
                        | components.roadmap.span;
                }

                """The roadmap on a phone: a list by week."""
                layer agenda {
                    components.roadmap.RoadmapAgenda
                        | components.roadmap.AgendaRow
                        | components.roadmap.AgendaSkeleton
                        | components.roadmap.AgendaWeek
                        | components.roadmap.WeekBar
                        | components.roadmap.agenda;
                }

                """What the roadmap page draws around it: its toolbar, notes and
                empty state."""
                layer roadmappage {
                    components.roadmap.RoadmapEmpty
                        | components.roadmap.RoadmapNotes
                        | components.roadmap.RoadmapToolbar;
                }
            }
        }

        """The Overview: its figures, what needs a person, its charts and its
        history."""
        layer dashboard {
            """The Overview's panel frame and charts: burn-up, throughput by day,
            sparks and their tips."""
            layer panels {
                components.dashboard.Panel
                    | components.dashboard.ChartTip
                    | components.dashboard.ChartAxes
                    | components.dashboard.BurnUpPlot
                    | components.dashboard.BurnUpChart
                    | components.dashboard.DayChart
                    | components.dashboard.ThroughputChart
                    | components.dashboard.Spark;
            }

            """What needs a person, grouped."""
            layer needs {
                components.dashboard.NeedsYou
                    | components.dashboard.NeedsGroup
                    | components.dashboard.NeedsRow
                    | components.dashboard.needsRows;
            }

            """The Overview's sentence and figures, its projects, the agents' week
            and a first run."""
            layer figures {
                components.dashboard.OverviewFigures
                    | components.dashboard.figureRows
                    | components.dashboard.Headline
                    | components.dashboard.ProjectBars
                    | components.dashboard.ProjectRow
                    | components.dashboard.AgentsWeek
                    | components.dashboard.FirstRun;
            }

            """The Overview's history: over time, its table and its filters."""
            layer history {
                components.dashboard.OverTime
                    | components.dashboard.HistoryTable
                    | components.dashboard.HistoryFilters;
            }
        }

        """What a visitor sees: the landing page, sign-in and sign-up, and setup."""
        layer front {
            """The landing page: the hero and its pictures, its sections, and its
            header and footer."""
            layer landing {
                """The landing page's hero and its pictures of the board."""
                layer shots {
                    components.landing.BoardShot
                        | components.landing.PhoneShot
                        | components.landing.shotData
                        | components.landing.Hero
                        | components.landing.PrimaryCta;
                }

                """The landing page's header, menu, footer and wordmark."""
                layer sitenav {
                    components.landing.SiteNav
                        | components.landing.SiteMenu
                        | components.landing.SiteFooter
                        | components.landing.Wordmark;
                }

                """The landing page's sections: features, how it works and the
                questions."""
                layer copy {
                    components.landing.Faq
                        | components.landing.FeatureCards
                        | components.landing.HowItWorks;
                }
            }

            """Sign-in and sign-up: the band, the password field and the single sign-
            on buttons."""
            layer auth {
                components.auth.AuthBand
                    | components.auth.AuthGlyphs
                    | components.auth.PasswordField
                    | components.auth.SsoButtons;
            }

            """Setup's card: its frame, its parts, the stepper and the steps it gives
            a workspace."""
            layer setup {
                components.setup.SetupCard
                    | components.setup.SetupParts
                    | components.setup.SetupSteps
                    | components.setup.SetupStepper
                    | components.setup.StepFoot;
            }

            """Setup's four steps: the workspace, GitHub, the agents and the tests."""
            layer setupsteps {
                components.setup.WorkspaceStep
                    | components.setup.GithubStep
                    | components.setup.GithubView
                    | components.setup.GithubPick
                    | components.setup.AgentsStep
                    | components.setup.AgentsKey
                    | components.setup.TestsStep;
            }
        }

        """The agents: each role's agent and skill file, the Agents page's views, and
        the chat."""
        layer ai {
            """Each role's agent: choosing a coding agent and key, the skill file,
            and the roles list."""
            layer agents {
                """Choosing a coding agent: the form, its key, its picks and its
                rows."""
                layer choose {
                    components.agents.ChooseAgent
                        | components.agents.ChooseFoot
                        | components.agents.ChooseForm
                        | components.agents.ChooseKey
                        | components.agents.PickMenu
                        | components.agents.RunnerRows
                        | components.agents.ScopePick
                        | components.agents.RunnerTabs
                        | components.agents.KeyField;
                }

                """A role's skill file: its head, menu and foot, and its allowed
                commands."""
                layer skill {
                    components.agents.SkillPane
                        | components.agents.SkillHead
                        | components.agents.SkillMenu
                        | components.agents.SkillFoot
                        | components.agents.AgentCommands
                        | components.agents.CommandsField
                        | components.agents.CommandsHead;
                }

                """The roles list beside the skill file, and the Agents page's tabs."""
                layer roles {
                    components.agents.RoleList
                        | components.agents.RoleAgent
                        | components.agents.AgentsPanel
                        | components.agents.AiTabs;
                }
            }

            """The Agents page's bar, its start card, the note of what came on, and
            the Activity view."""
            layer aiview {
                components.ai.AiState
                    | components.ai.CameOnNote
                    | components.ai.RunLine
                    | components.ai.RunList
                    | components.ai.StartCard
                    | components.ai.WhatIsSent;
            }

            """The chat: its dock, head, log, turns and composer, its history and its
            button."""
            layer chat {
                components.chat.ChatButton
                    | components.chat.ChatComposer
                    | components.chat.ChatDock
                    | components.chat.ChatHead
                    | components.chat.ChatHistory
                    | components.chat.ChatKeyNote
                    | components.chat.ChatLog
                    | components.chat.ChatTurnView
                    | components.chat.Waiting;
            }
        }

        """The app's frame: the sidebar, the phone's bars, a project page's head,
        shortcuts and toasts."""
        layer chrome {
            """The sidebar: its links, its projects, the AI link, the workspace menu
            and the mark."""
            layer sidebar {
                components.chrome.Sidebar
                    | components.chrome.SidebarAi
                    | components.chrome.SidebarLink
                    | components.chrome.SidebarProjects
                    | components.chrome.WorkspaceMenu
                    | components.chrome.HelpItems
                    | components.chrome.GettingStarted
                    | components.chrome.GuideRow
                    | components.chrome.Mark;
            }

            """The phone's header, its project picker and its tab bar."""
            layer phone {
                components.chrome.PhoneHeader
                    | components.chrome.PhoneProject
                    | components.chrome.TabBar;
            }

            """A project page's head and its project picker."""
            layer heads {
                components.common.ProjectHead | components.common.ProjectLine;
            }

            """The rest of the frame: its events, the keyboard sheet, shortcuts,
            setup's bar and toasts."""
            layer frame {
                components.chrome.ChromeEvents
                    | components.chrome.KeyboardSheet
                    | components.chrome.Shortcuts
                    | components.chrome.SetupBar
                    | components.chrome.Toasts;
            }
        }

        """The Settings window: each section, GitHub's, the MCP tokens, projects,
        roles and the AI keys."""
        layer settings {
            """What a settings section is made of: its panel, header, rows, add row
            and copy line."""
            layer settingparts {
                components.workspace.SectionPanel
                    | components.workspace.SectionHeader
                    | components.workspace.SettingRow
                    | components.workspace.AddRow
                    | components.workspace.CopyLine;
            }

            """Settings › GitHub: connecting, the repositories, their issues and pull
            requests."""
            layer github {
                """GitHub's cards and tables: connect, scopes, the repository picker,
                issues, pull requests."""
                layer ghparts {
                    components.github.AutomationRow
                        | components.github.ConnectCard
                        | components.github.ConnectScopes
                        | components.github.ContentsNote
                        | components.github.IssueImportTable
                        | components.github.PrTable
                        | components.github.ReconnectBanner
                        | components.github.RepoPicker
                        | components.github.RepoRail;
                }

                """Settings › GitHub's section: its frame, head, menu, lists and
                search."""
                layer ghsection {
                    components.workspace.GithubFrame
                        | components.workspace.GithubHead
                        | components.workspace.GithubListBar
                        | components.workspace.GithubMenu
                        | components.workspace.GithubNoRepo
                        | components.workspace.GithubRepoCard
                        | components.workspace.GithubRepoList
                        | components.workspace.GithubSearchBox
                        | components.workspace.GithubSection;
                }
            }

            """Settings › MCP: the access tokens, the dialog that makes one and the
            token shown once."""
            layer mcptokens {
                components.workspace.McpSection
                    | components.workspace.McpTokenDialog
                    | components.workspace.McpTokenMade
                    | components.workspace.McpTokenRow;
            }

            """A project's Settings tab, and Settings › Projects with its table and
            dialogs."""
            layer projectsettings {
                """A project's Settings tab: its repositories and their switches, Runs
                on its own, its name and Archive."""
                layer projecttab {
                    components.projects.ProjectSettings
                        | components.projects.ProjectRepoGroup
                        | components.projects.ProjectRepos
                        | components.projects.RepoSwitches
                        | components.projects.OnItsOwn
                        | components.projects.ProjectBasics
                        | components.projects.ProjectArchive;
                }

                """Settings › Projects: the list, and the dialog that makes or renames
                a project."""
                layer projectlist {
                    components.projects.NewProject
                        | components.projects.ProjectDialog
                        | components.projects.ProjectTable
                        | components.workspace.ProjectsSection;
                }
            }

            """Settings › Flow line and roles: each role and the steps it owns, read
            only."""
            layer rolesettings {
                components.workspace.RoleRow
                    | components.workspace.RolesFrame
                    | components.workspace.RolesSection;
            }

            """Settings › General, Appearance and Account."""
            layer general {
                components.workspace.OrganizationSection
                    | components.workspace.PreferencesSection
                    | components.settings.AccountSection;
            }

            """The Agents page's Settings tab: a key row for each maker, the daily
            limit, what is sent and Ready for agents."""
            layer aisettings {
                components.ai.AgentSettings
                    | components.ai.ReadyList
                    | components.settings.AiKeyRow
                    | components.settings.AiLimitRow
                    | components.settings.AiSentRow;
            }

            """The Settings window: its nav and the pane that holds one section."""
            layer window {
                components.settings.SettingsWindow
                    | components.settings.SettingsNav
                    | components.settings.MoreTop
                    | components.settings.SettingsPane;
            }
        }

        """The routes, one file a page."""
        layer routes {
            """A project's pages: the board, the flow line, the roadmap and its
            settings."""
            layer projectpages {
                pages.board | pages.flowlines | pages.roadmap | pages.project;
            }

            pages.agent
                | pages.ai
                | pages.overview
                | pages.workspace
                | pages.github
                | pages.layout
                | pages.setup
                | pages.index
                | pages.login;
        }
    }

    """Inside a sandbox: the bridge beside a coding agent, and the sandbox's one way
    out."""
    layer sandbox { bridge.*; }

    main;
}

graph spaces {
    space api: native { models | services.*; }
    space site: browser { entry main; pages.* | components.* | lib.*; }

    space sandbox: native { entry bridge.main; bridge.*; }

    app flowline { run api; serve site; }
    app bridge { run sandbox; }
}

graph import {
    edge Agenda: agenda --> projectpages;
    edge Agents: agents --> aisettings | aiview | routes | setupsteps;
    edge Agentsetup: agentsetup --> aisettings
        | client
        | clientstate
        | dashboard
        | delivery
        | doors
        | figures
        | front
        | lanes
        | mcptokens
        | projectpages
        | routes
        | services.tasks.tasks
        | settings
        | setupsteps
        | sync
        | views;
    edge Ai: ai --> chrome | front | routes | settings;
    edge Aisettings: aisettings --> projectsettings | projecttab | routes;
    edge Aiview: aiview --> aisettings | routes | setupsteps;
    """Pages and components call the walkers; the server never reads the browser's
    code."""
    edge Api: api --> board | checklist | kit | projectpages | routes | sheet | site;
    edge Auth: auth --> routes;
    edge Basics: basics --> agenda
        | agents
        | aisettings
        | aiview
        | auth
        | boardpage
        | canvas
        | card
        | cells
        | chat
        | checklist
        | choose
        | clientstate
        | columns
        | controls
        | figures
        | filters
        | flowbase
        | flowlines
        | flowpage
        | frame
        | general
        | ghparts
        | ghsection
        | github
        | groups
        | history
        | kit
        | lib.ready
        | lib.setup
        | linestation
        | mcptokens
        | needs
        | newtask
        | parts
        | phone
        | projectlist
        | projectpages
        | projectsettings
        | projecttab
        | roadmap
        | roadmappage
        | roles
        | routes
        | rows
        | runs
        | setup
        | setupsteps
        | sheet
        | sheetparts
        | sidebar
        | skill
        | stepline
        | steppanel
        | steps
        | surfaces
        | timeline
        | ui
        | window;
    edge Board: board --> ai | routes;
    edge Boardpage: boardpage --> projectpages;
    edge Canvas: canvas --> linestation | projectpages;
    edge Card: card --> components.board.AgentRunRow;
    edge Cells: cells --> columns | groups | projectpages | sheet | sheetparts;
    edge Chat: chat --> heads | routes;
    edge Checklist: checklist --> components.board.TaskDialog;
    edge Choose: choose --> aisettings | aiview | routes | setupsteps | skill;
    edge Chrome: chrome --> routes | settings;
    edge Client: client --> ai
        | aisettings
        | board
        | chat
        | chrome
        | dashboard
        | front
        | kit
        | plan
        | projectpages
        | projectsettings
        | projecttab
        | routes
        | settings
        | setupsteps;
    edge Clientstate: clientstate --> agenda
        | agents
        | aisettings
        | aiview
        | auth
        | boardpage
        | card
        | chat
        | choose
        | filters
        | frame
        | general
        | ghsection
        | github
        | heads
        | kit
        | lib.ready
        | lib.repos
        | lib.setup
        | marks
        | parts
        | phone
        | projectlist
        | projectpages
        | projectsettings
        | projecttab
        | roadmap
        | roles
        | routes
        | runs
        | setupsteps
        | sidebar
        | skill
        | steps
        | timeline
        | window;
    edge Columns: columns --> filters | projectpages;
    edge Controls: controls --> aisettings
        | aiview
        | auth
        | boardpage
        | card
        | chat
        | checklist
        | choose
        | figures
        | filters
        | flowpage
        | frame
        | general
        | ghparts
        | ghsection
        | history
        | mcptokens
        | newtask
        | parts
        | projectlist
        | projecttab
        | roadmappage
        | routes
        | settingparts
        | setup
        | setupsteps
        | sheet
        | sheetparts
        | shots
        | sidebar
        | sitenav
        | skill
        | steppanel
        | surfaces;
    edge Copy: copy --> routes;
    edge Dashboard: dashboard --> routes;
    edge Delivery: delivery --> doors | lanes | views;
    edge Figures: figures --> history | routes;
    edge Filters: filters --> projectpages;
    edge Flowbase: flowbase --> canvas
        | flowpage
        | linestation
        | projectpages
        | roadmappage
        | setup
        | steppanel;
    edge Flowlines: flowlines --> projectpages | roadmap | setup;
    edge Flowpage: flowpage --> projectpages;
    edge Frame: frame --> routes;
    edge Front: front --> routes;
    edge General: general --> window;
    edge Ghparts: ghparts --> ghsection | projecttab;
    edge Ghsection: ghsection --> window;
    edge Github: github --> projectsettings | window;
    edge Groundwork: groundwork --> agentsetup
        | board
        | client
        | delivery
        | doors
        | filters
        | ghsection
        | github
        | lanes
        | projectlist
        | projectpages
        | projectsettings
        | routes
        | services.tasks.tasks
        | settings
        | sheet
        | sync
        | views;
    edge Groupparts: groupparts --> aisettings | projectsettings | projecttab | sidebar;
    edge Groups: groups --> projectpages;
    edge Heads: heads --> phone | projectpages;
    edge History: history --> routes;
    edge Kit: kit --> agents
        | ai
        | aisettings
        | aiview
        | board
        | boardpage
        | chrome
        | dashboard
        | frame
        | front
        | general
        | phone
        | plan
        | projectlist
        | projectsettings
        | routes
        | settings
        | sheet
        | sheetparts
        | sidebar
        | skill
        | window;
    edge Landing: landing --> routes;
    edge Lanes: lanes --> board
        | client
        | clientstate
        | doors
        | front
        | projectpages
        | routes
        | runs
        | setupsteps;
    edge Linestation: linestation --> projectpages;
    edge Marks: marks --> agenda
        | agents
        | aisettings
        | aiview
        | auth
        | boardpage
        | canvas
        | card
        | cells
        | chat
        | choose
        | columns
        | components.common.CommandPalette
        | figures
        | filters
        | flowlines
        | flowpage
        | frame
        | general
        | ghparts
        | ghsection
        | github
        | groups
        | heads
        | landing
        | linestation
        | mcptokens
        | needs
        | newtask
        | parts
        | phone
        | projectlist
        | projectsettings
        | roadmap
        | roadmappage
        | roles
        | rolesettings
        | routes
        | rows
        | runs
        | settingparts
        | setup
        | setupsteps
        | sheet
        | sheetparts
        | shots
        | sidebar
        | skill
        | stepline
        | steppanel
        | timeline
        | window;
    edge Mcptokens: mcptokens --> window;
    edge Needs: needs --> routes;
    edge Newtask: newtask --> projectpages;
    edge Panels: panels --> figures | history | needs | routes;
    edge Parts: parts --> agents
        | aiview
        | boardpage
        | card
        | chat
        | choose
        | filters
        | flowlines
        | flowpage
        | ghsection
        | github
        | history
        | mcptokens
        | newtask
        | projectlist
        | projectpages
        | projectsettings
        | projecttab
        | roadmap
        | roadmappage
        | roles
        | rolesettings
        | routes
        | runs
        | setup
        | setupsteps
        | sheet
        | sheetparts
        | skill
        | steps;
    edge Phone: phone --> routes;
    edge Plan: plan --> front | routes;
    edge Projectlist: projectlist --> projecttab | routes | window;
    edge Projectsettings: projectsettings --> projectpages | routes | window;
    edge Projecttab: projecttab --> projectpages;
    edge Roadmap: roadmap --> projectpages;
    edge Roadmappage: roadmappage --> projectpages;
    edge Roles: roles --> routes;
    edge Rolesettings: rolesettings --> window;
    edge Rows: rows --> columns | projectpages | sheet;
    edge Runs: runs --> aiview | chat | sheet;
    edge Setupsteps: setupsteps --> routes;
    edge Tasks: services.tasks.tasks --> delivery | doors | sync | views;
    edge Settingparts: settingparts --> aisettings
        | general
        | ghsection
        | github
        | mcptokens
        | projectlist
        | projectsettings
        | projecttab
        | rolesettings;
    edge Settings: settings --> routes;
    edge Setup: setup --> routes | setupsteps;
    """The types and the fixed lists are read on both sides, and read neither."""
    edge Shared: shared --> agenda
        | agents
        | agentsetup
        | ai
        | aisettings
        | aiview
        | api
        | board
        | boardpage
        | canvas
        | card
        | cells
        | chat
        | checklist
        | choose
        | chrome
        | client
        | clientstate
        | dashboard
        | delivery
        | doors
        | figures
        | filters
        | flowbase
        | flowlines
        | front
        | ghparts
        | ghsection
        | github
        | groundwork
        | groups
        | heads
        | kit
        | landing
        | lanes
        | linestation
        | marks
        | mcptokens
        | needs
        | newtask
        | phone
        | plan
        | projectlist
        | projectpages
        | projectsettings
        | projecttab
        | roadmap
        | roles
        | rolesettings
        | routes
        | rows
        | runs
        | settings
        | setup
        | setupsteps
        | sheet
        | sheetparts
        | sidebar
        | site
        | sitenav
        | skill
        | steppanel
        | steps
        | sync
        | timeline
        | views
        | window;
    edge Sheet: sheet --> newtask | projectpages;
    edge Sheetparts: sheetparts --> components.board.TaskDialog | newtask;
    edge Shots: shots --> routes;
    edge Sidebar: sidebar --> frame | phone | routes | window;
    edge Sitenav: sitenav --> routes;
    edge Skill: skill --> roles;
    edge Stepline: stepline --> projectpages;
    edge Steppanel: steppanel --> projectpages;
    edge Steps: steps --> card | chat;
    edge Surfaces: surfaces --> agenda
        | aiview
        | boardpage
        | canvas
        | cells
        | chat
        | choose
        | columns
        | components.common.CommandPalette
        | figures
        | filters
        | flowpage
        | frame
        | general
        | ghparts
        | ghsection
        | heads
        | history
        | mcptokens
        | needs
        | newtask
        | panels
        | parts
        | phone
        | projectlist
        | projectpages
        | roles
        | rolesettings
        | routes
        | setupsteps
        | sheet
        | sheetparts
        | sidebar
        | skill
        | stepline
        | steppanel
        | steps
        | timeline
        | window;
    edge Sync: sync --> client
        | front
        | ghsection
        | github
        | projectpages
        | routes
        | settings
        | setupsteps
        | views;
    edge Timeline: timeline --> agenda | projectpages;
    edge Ui: ui --> agents
        | aisettings
        | aiview
        | auth
        | boardpage
        | chat
        | columns
        | components.common.CommandPalette
        | figures
        | filters
        | flowlines
        | frame
        | general
        | github
        | heads
        | history
        | landing
        | mcptokens
        | needs
        | newtask
        | panels
        | parts
        | phone
        | projectpages
        | projectsettings
        | roadmap
        | rolesettings
        | routes
        | rows
        | runs
        | settingparts
        | setup
        | setupsteps
        | sheet
        | sidebar
        | stepline
        | window;
    edge Views: views --> client
        | clientstate
        | dashboard
        | doors
        | kit
        | needs
        | projectlist
        | projectpages
        | projectsettings
        | projecttab
        | routes
        | settings;
    edge Window: window --> routes;

    bridge.acp ++> bridge.run { Agent, AgentFailed }
    bridge.egress ++> bridge.main { keep_door }
    bridge.egress ++> bridge.model { pipe }
    bridge.git ++> bridge.model { PROXY_USER }
    bridge.git ++> bridge.run {
        Checkout,
        GitFailed,
        binary_paths,
        clone,
        shown_diff,
        surroundings,
    }
    bridge.model ++> bridge.run { DOOR_HOST, Door, made_door, made_stand_in }
    bridge.policy ++> bridge.run {
        NO_ONCE,
        SAID_NO,
        NO_ANSWER,
        Verdict,
        allowance,
        decide,
        once_options,
        refusal,
    }
    bridge.policy ++> bridge.relay { command_of }
    bridge.relay ++> bridge.run { Relay, EVENTS_MOST }
    bridge.relay ++> bridge.sync { Relay }
    bridge.run ++> bridge.main { carry_out }
    bridge.sync ++> bridge.run { Line }
    components.common.Chevron ++> components.agents.RoleList { Chevron }
    components.common.AiMark ++> components.agents.RoleList { AiMark }
    components.common.StepBadge ++> components.agents.RoleList { StepIcon }
    lib.agents ++> components.agents.RoleList { keyTrouble, stepsOf }
    models ++> components.agents.RoleList { AgentView, AiKeys, StepView }
    components.agents.RoleAgent ++> components.agents.RoleList { RoleAgent }
    components.common.glyphs ++> components.agents.RoleAgent { WarnIcon }
    lib.runs ++> components.agents.RoleAgent { codingAgent }
    constants ++> components.agents.RunnerRows { ACP_AGENTS }
    lib.agents ++> components.agents.RunnerRows { keyOf, keyTrouble, makerOf }
    models ++> components.agents.RunnerRows { AiKeys }
    components.ui.dialog ++> components.agents.ChooseAgent {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
        DialogDescription,
    }
    components.ui.sheet ++> components.agents.ChooseAgent {
        Sheet,
        SheetContent,
        SheetHeader,
        SheetTitle,
        SheetDescription,
    }
    components.agents.PickMenu ++> components.agents.ChooseForm { PickMenu }
    components.agents.ChooseKey ++> components.agents.ChooseForm { ChooseKey }
    components.agents.ScopePick ++> components.agents.ChooseForm { ScopePick }
    components.ui.input ++> components.agents.ChooseKey { Input }
    components.ui.label ++> components.agents.ChooseKey { Label }
    components.ui.label ++> components.agents.ScopePick { Label }
    lib.agents ++> components.agents.ScopePick { countWord }
    components.agents.RunnerRows ++> components.agents.ChooseForm { RunnerRows }
    components.common.ErrorNote ++> components.agents.ChooseForm { ErrorNote }
    components.agents.ChooseFoot ++> components.agents.ChooseForm { ChooseFoot }
    components.ui.button ++> components.agents.ChooseFoot { Button }
    components.ui.label ++> components.agents.ChooseForm { Label }
    lib.agents ++> components.agents.ChooseForm {
        chatNote,
        keyOf,
        makerOf,
        modelOptions,
        willRun,
    }
    lib.runs ++> components.agents.ChooseForm { codingAgent }
    models ++> components.agents.ChooseForm { AiKeys }
    components.agents.SkillMenu ++> components.agents.SkillHead { SkillMenu }
    components.agents.PickMenu ++> components.agents.SkillHead { PickMenu }
    components.common.Chevron ++> components.agents.SkillHead { Chevron }
    components.ui.button ++> components.agents.SkillHead { Button }
    lib.agents ++> components.agents.SkillHead { modelOptions }
    lib.runs ++> components.agents.SkillHead { codingAgent }
    models ++> components.agents.SkillHead { AgentView }
    components.common.CommandPalette ++> components.agents.SkillMenu { PageIcon }
    components.ui.button ++> components.agents.SkillMenu { Button }
    components.ui.dropdown_menu ++> components.agents.SkillMenu {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuItem,
        DropdownMenuSeparator,
    }
    lib.agents ++> components.agents.SkillMenu { readSkill, downloadSkill }
    lib.run ++> components.agents.SkillMenu { launch }
    models ++> components.agents.SkillMenu { AgentView }
    components.agents.SkillHead ++> components.agents.SkillPane { SkillHead }
    components.common.ErrorNote ++> components.agents.SkillPane { ErrorNote }
    components.common.Markdown ++> components.agents.SkillPane { Markdown }
    components.ui.textarea ++> components.agents.SkillPane { Textarea }
    constants ++> components.agents.SkillPane { AGENT_SETUP }
    components.agents.AgentCommands ++> components.agents.SkillPane { AgentCommands }
    components.agents.SkillFoot ++> components.agents.SkillPane { SkillFoot }
    models ++> components.agents.SkillPane { AgentView }
    components.common.glyphs ++> components.agents.SkillFoot { LockIcon }
    constants ++> components.agents.SkillFoot { AGENT_SETUP }
    lib.agents ++> components.agents.SkillFoot { countText, placesText }
    components.agents.CommandsHead ++> components.agents.AgentCommands { CommandsHead }
    components.agents.CommandsField ++> components.agents.AgentCommands {
        CommandsField,
    }
    lib.agents ++> components.agents.AgentCommands { commandLines, commandsProblem }
    lib.run ++> components.agents.AgentCommands { launch }
    models ++> components.agents.AgentCommands { AgentView }
    components.ui.button ++> components.agents.CommandsHead { Button }
    lib.agents ++> components.agents.CommandsHead { answeredOn, placesText }
    models ++> components.agents.CommandsHead { AgentView }
    components.common.ErrorNote ++> components.agents.CommandsField { ErrorNote }
    components.ui.textarea ++> components.agents.CommandsField { Textarea }
    constants ++> components.agents.CommandsField { AGENT_SETUP }
    models ++> components.agents.CommandsField { AgentView }
    components.agents.RoleList ++> components.agents.AgentsPanel { RoleList }
    components.agents.SkillPane ++> components.agents.AgentsPanel { SkillPane }
    components.common.LoadFailed ++> components.agents.AgentsPanel { LoadFailed }
    components.ui.skeleton ++> components.agents.AgentsPanel { Skeleton }
    lib.agents ++> components.agents.AgentsPanel {
        askedAgent,
        editPlaces,
        runsOn,
        saveAgentEdits,
    }
    lib.run ++> components.agents.AgentsPanel { launch }
    lib.workspace ++> components.agents.AgentsPanel { loadWorkspace, forgetWorkspace }
    models ++> components.agents.AgentsPanel { AgentView, AiKeys, StepView }
    components.dashboard.Panel ++> components.dashboard.AgentsWeek { Panel }
    lib.dates ++> components.dashboard.AgentsWeek { todayIso }
    models ++> components.dashboard.AgentsWeek { AgentView }
    services.agents.crew ++> components.dashboard.AgentsWeek { ListAgents }
    components.dashboard.AgentsWeek ++> pages.overview { AgentsWeek }
    components.chat.ChatButton ++> pages.overview { ChatButton }
    components.common.glyphs ++> components.agents.KeyField { Spinner }
    components.ui.button ++> components.agents.KeyField { Button }
    components.ui.input ++> components.agents.KeyField { Input }
    components.ui.label ++> components.agents.KeyField { Label }
    lib.run ++> components.agents.KeyField { launch }
    components.ui.select ++> components.agents.PickMenu {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    components.ui.button ++> components.ai.AiState { Button }
    lib.agents ++> components.ai.AiState { AgentsWords }
    components.agents.KeyField ++> components.ai.StartCard { KeyField }
    components.agents.RunnerTabs ++> components.ai.StartCard { RunnerTabs }
    components.ai.WhatIsSent ++> components.ai.StartCard { WhatIsSent }
    components.common.ErrorNote ++> components.ai.StartCard { ErrorNote }
    components.ui.button ++> components.ai.StartCard { Button }
    lib.agents ++> components.ai.StartCard { agentsWords, chatNote, keyOf, makerOf }
    models ++> components.ai.StartCard { AiKeys }
    constants ++> components.ai.WhatIsSent { ACP_AGENTS }
    lib.agents ++> components.ai.WhatIsSent { CHAT_AGENT, makerOf }
    constants ++> components.agents.RunnerTabs { ACP_AGENTS }
    components.ui.label ++> components.agents.RunnerTabs { Label }
    components.ui.button ++> components.ai.CameOnNote { Button }
    components.ui.skeleton ++> components.ai.AiState { Skeleton }
    components.board.AgentRunRow ++> components.ai.RunLine { runStatus, runLine }
    components.common.AiMark ++> components.ai.RunLine { AiMark }
    components.common.CommandPalette ++> components.ai.RunLine { PageIcon }
    components.ui.button ++> components.ai.RunLine { Button }
    constants ++> components.ai.RunLine { RUN_NAMES }
    lib.dates ++> components.ai.RunLine { prettyDay }
    models ++> components.ai.RunLine { AgentRunLine }
    components.ai.RunLine ++> components.ai.RunList { RunLine }
    components.ui.button ++> components.ai.RunList { Button }
    components.ui.skeleton ++> components.ai.RunList { Skeleton }
    models ++> components.ai.RunList { AgentRunLine }
    components.board.sheet.GrowText ++> components.chat.ChatComposer { GrowText }
    components.ui.button ++> components.chat.ChatComposer { Button }
    lib.run ++> components.chat.ChatComposer { launch }
    components.chat.ChatComposer ++> components.chat.ChatDock { ChatComposer }
    components.chat.ChatHead ++> components.chat.ChatDock { ChatHead }
    components.chat.ChatHistory ++> components.chat.ChatDock { ChatHistory }
    components.chat.ChatLog ++> components.chat.ChatDock { ChatLog }
    components.ui.sheet ++> components.chat.ChatDock { Sheet, SheetContent, SheetTitle }
    constants ++> components.chat.ChatDock { ROLE_AGENT_MODEL }
    lib.agents ++> components.chat.ChatDock { modelShort }
    lib.chat ++> components.chat.ChatDock {
        CHAT_EVENT,
        chatState,
        chatTurns,
        chatAfter,
        changedTasks,
        tellTasksChanged,
        keptChat,
        keepChat,
        startChat,
        sendChat,
        stopChat,
        listChats,
    }
    lib.project ++> components.chat.ChatDock { currentProject }
    lib.run ++> components.chat.ChatDock { launch }
    lib.runs ++> components.chat.ChatDock { codingAgent, mergeEvents }
    lib.workspace ++> components.chat.ChatDock { cachedProjects, chatNeedsKey }
    models ++> components.chat.ChatDock { ChatView, ChatLine, RunEventView }
    components.common.AiMark ++> components.chat.ChatHead { AiMark }
    components.ui.button ++> components.chat.ChatHead { Button }
    lib.dates ++> components.chat.ChatHistory { prettyDay }
    models ++> components.chat.ChatHistory { ChatLine }
    components.chat.ChatTurnView ++> components.chat.ChatLog { ChatTurnView }
    components.chat.Waiting ++> components.chat.ChatLog { Waiting }
    components.chat.ChatKeyNote ++> components.chat.ChatLog { ChatKeyNote }
    lib.chat ++> components.chat.ChatLog { ChatTurn }
    components.ui.button ++> components.chat.ChatKeyNote { Button }
    lib.agents ++> components.chat.ChatKeyNote { CHAT_AGENT, makerOf }
    lib.runs ++> components.chat.ChatKeyNote { codingAgent }
    components.board.run.RunStep ++> components.chat.ChatTurnView { RunStep }
    lib.chat ++> components.chat.ChatTurnView { ChatTurn }
    lib.runs ++> components.chat.ChatTurnView { RunMoment }
    components.common.AiMark ++> components.chat.Waiting { AiMark }
    components.ui.button ++> components.chat.Waiting { Button }
    components.auth.AuthGlyphs ++> components.auth.PasswordField { EyeGlyph, RuleGlyph }
    components.ui.input ++> components.auth.PasswordField { Input }
    components.ui.label ++> components.auth.PasswordField { Label }
    components.common.glyphs ++> components.auth.SsoButtons { Spinner }
    lib.auth ++> components.auth.SsoButtons { ssoWays, ssoStart }
    lib.run ++> components.auth.SsoButtons { launch, shared, Kept }
    lib.session ++> components.auth.SsoButtons { LIVE_KEY }
    components.common.AiMark ++> components.board.AgentRunRow { AiMark }
    components.board.run.CodingRun ++> components.board.AgentRunRow { CodingRun }
    components.board.run.RunActions ++> components.board.AgentRunRow { RunActions }
    constants ++> components.board.AgentRunRow { AGENT_LIMITS }
    lib.runs ++> components.board.AgentRunRow { codingStatus, codingLine }
    models ++> components.board.AgentRunRow { AgentRunView }
    components.board.AgentRunRow ++> components.board.AgentRuns { AgentRunRow }
    components.common.LoadFailed ++> components.board.AgentRuns { StaleDataStrip }
    constants ++> components.board.AgentRuns { RUN_NAMES }
    lib.failure ++> components.board.AgentRuns { failureOf }
    lib.run ++> components.board.AgentRuns { launch }
    models ++> components.board.AgentRuns { AgentRunView }
    services.agents.agents ++> components.board.AgentRuns { ListRuns }
    lib.runs ++> components.board.AgentRuns { actOn, anyOpen }
    components.common.AiMark ++> components.board.AiChip { AiMark }
    models ++> components.board.AiChip { TaskRow }
    components.common.CommandPalette ++> components.board.BoardActions { PageIcon }
    components.common.glyphs ++> components.board.BoardActions { Spinner }
    components.ui.button ++> components.board.BoardActions { Button }
    lib.keys ++> components.board.BoardActions { keyHint }
    lib.run ++> components.board.BoardSearch { launch }
    components.ui.skeleton ++> components.board.BoardSkeleton { Skeleton }
    lib.session ++> components.board.BoardSkeleton { STEPS_KEY }
    components.board.ChecklistAdd ++> components.board.Checklist { ChecklistAdd }
    components.board.ChecklistRow ++> components.board.Checklist { ChecklistRow }
    lib.run ++> components.board.Checklist { launch }
    models ++> components.board.Checklist { TaskView }
    services.tasks.tasks ++> components.board.Checklist {
        AddChecklistItem,
        SetChecklistItem,
        RemoveChecklistItem,
    }
    lib.run ++> components.board.ChecklistAdd { launch }
    components.ui.checkbox ++> components.board.ChecklistRow { Checkbox }
    lib.run ++> components.board.ChecklistRow { launch }
    components.board.ColumnGuide ++> components.board.ColumnHandle { ColumnGuide }
    lib.run ++> components.board.ColumnHandle { launch }
    components.board.ColumnHandle ++> components.board.ColumnHeads { ColumnHandle }
    components.board.TaskCells ++> components.board.ColumnHeads { GROUP_COLUMNS }
    components.board.columnWidths ++> components.board.ColumnHeads {
        clampWidth,
        fitWidth,
        headWidth,
        loadWidths,
        keepWidths,
        applyWidths,
        MIN_WIDTH,
        MAX_WIDTH,
        MIN_TITLE,
        MAX_TITLE,
    }
    components.board.columnWidths ++> components.board.DisplayMenu { resetWidths }
    components.common.Chevron ++> components.board.DisplayMenu { Chevron }
    components.ui.dropdown_menu ++> components.board.DisplayMenu {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuItem,
        DropdownMenuCheckboxItem,
        DropdownMenuSeparator,
    }
    components.board.FacetRow ++> components.board.FacetList { FacetRow }
    components.board.BoardSearch ++> components.board.FilterBar { BoardSearch }
    components.board.DisplayMenu ++> components.board.FilterBar { DisplayMenu }
    components.board.FilterMenu ++> components.board.FilterBar {
        FilterMenu,
        optionLabel,
    }
    components.board.FilterPanel ++> components.board.FilterBar { facetOf }
    components.board.FilterSheet ++> components.board.FilterBar { FilterSheet }
    components.ui.button ++> components.board.FilterBar { Button }
    lib.facets ++> components.board.FilterBar { DUE_CHOICES }
    components.board.FilterPanel ++> components.board.FilterMenu { FilterPanel }
    components.ui.popover ++> components.board.FilterMenu {
        Popover,
        PopoverTrigger,
        PopoverContent,
    }
    lib.run ++> components.board.FilterMenu { launch }
    components.board.FacetList ++> components.board.FilterPanel { FacetList }
    components.board.FilterPanel ++> components.board.FilterSheet { FilterPanel }
    components.ui.button ++> components.board.FilterSheet { Button }
    components.ui.checkbox ++> components.board.FilterSheet { Checkbox }
    components.ui.sheet ++> components.board.FilterSheet {
        Sheet,
        SheetContent,
        SheetHeader,
        SheetTitle,
    }
    lib.run ++> components.board.FilterSheet { launch }
    components.ui.button ++> components.board.FilteredEmpty { Button }
    components.ui.button ++> components.board.FirstTask { Button }
    constants ++> components.board.GitHubChip { MERGE_SUGGEST_STATUSES }
    lib.run ++> components.board.GitHubChip { launch }
    models ++> components.board.GitHubChip { TaskRow }
    components.common.DatePicker ++> components.board.MoveDialog { DatePicker }
    components.common.KindGlyph ++> components.board.MoveDialog { KindGlyph }
    components.common.glyphs ++> components.board.MoveDialog { Spinner }
    components.ui.button ++> components.board.MoveDialog { Button }
    components.ui.dialog ++> components.board.MoveDialog {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
        DialogDescription,
        DialogFooter,
    }
    components.ui.input ++> components.board.MoveDialog { Input }
    components.ui.label ++> components.board.MoveDialog { Label }
    components.ui.textarea ++> components.board.MoveDialog { Textarea }
    constants ++> components.board.MoveDialog { BAD_PR, is_pr_link }
    components.ui.dropdown_menu ++> components.board.MoveMenu {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuLabel,
        DropdownMenuItem,
    }
    lib.keys ++> components.board.MoveMenu { keyHint }
    lib.run ++> components.board.MoveMenu { launch }
    models ++> components.board.MoveMenu { StepView }
    components.board.sheet.NewTaskChips ++> components.board.NewTaskDialog {
        NewTaskChips,
    }
    components.board.sheet.NewTaskMore ++> components.board.NewTaskDialog {
        NewTaskMore,
    }
    components.common.glyphs ++> components.board.NewTaskDialog { Spinner }
    components.ui.button ++> components.board.NewTaskDialog { Button }
    components.ui.dialog ++> components.board.NewTaskDialog {
        Dialog,
        DialogContent,
        DialogTitle,
        DialogDescription,
    }
    components.ui.switch ++> components.board.NewTaskDialog { Switch }
    lib.keys ++> components.board.NewTaskDialog { keyHint }
    lib.run ++> components.board.NewTaskDialog { launch }
    models ++> components.board.NewTaskDialog { Project }
    components.ui.button ++> components.board.NoFlowLine { Button }
    components.board.MoveMenu ++> components.board.RowMove { MoveMenu }
    lib.keys ++> components.board.RowMove { keyHint }
    lib.run ++> components.board.RowMove { launch }
    models ++> components.board.RowMove { TaskRow }
    lib.run ++> components.board.RowShell { launch }
    components.board.RowSwipe ++> components.board.RowShell { RowSwipe }
    components.board.swipeMath ++> components.board.RowShell {
        ACT_W,
        LONG_MS,
        SLOP,
        onPhone,
        slideTo,
        restAt,
    }
    lib.run ++> components.board.RowSwipe { launch }
    components.board.RowShell ++> components.board.StepDrop { DRAG_TYPE }
    lib.run ++> components.board.StepDrop { launch }
    components.board.StepDrop ++> components.board.StepGroup { StepDrop }
    components.board.StepHeader ++> components.board.StepGroup { StepHeader }
    components.board.TaskLine ++> components.board.StepGroup { TaskLine }
    models ++> components.board.StepGroup { TaskRow }
    components.board.StepAdd ++> components.board.StepHeader { StepAdd }
    components.board.StepHeadName ++> components.board.StepHeader { StepHeadName }
    components.common.glyphs ++> components.board.StepHeader { ClockIcon }
    components.board.AiChip ++> components.board.TaskCells { AiChip }
    components.board.GitHubChip ++> components.board.TaskCells { ghNumber, ghHref }
    components.board.taskFacts ++> components.board.TaskCells { dueWords, isLate }
    models ++> components.board.TaskCells { TaskRow, StepView }
    components.common.glyphs ++> components.board.TaskCells { ClockIcon }
    components.board.AgentRuns ++> components.board.TaskDialog { AgentRuns }
    components.board.Checklist ++> components.board.TaskDialog { ChecklistEditor }
    components.board.MoveMenu ++> components.board.TaskDialog { routeFrom }
    components.board.TravelLog ++> components.board.TaskDialog { TravelLog }
    components.board.sheet.AddFields ++> components.board.TaskDialog { AddFields }
    components.board.sheet.DeleteTaskDialog ++> components.board.TaskDialog {
        DeleteTaskDialog,
    }
    components.board.sheet.GrowText ++> components.board.TaskDialog { GrowText }
    components.board.sheet.IssueMaker ++> components.board.TaskDialog { IssueMaker }
    components.board.sheet.LinkRow ++> components.board.TaskDialog { LinkRow }
    components.board.sheet.PropRow ++> components.board.TaskDialog {
        PropRow,
        GHOST_SELECT,
        GHOST_INPUT,
        GHOST_DATE,
    }
    components.board.sheet.SheetFamily ++> components.board.TaskDialog { SheetFamily }
    components.board.sheet.SheetFooter ++> components.board.TaskDialog { SheetFooter }
    components.board.sheet.SheetHead ++> components.board.TaskDialog { SheetHead }
    components.board.sheet.SheetNotes ++> components.board.TaskDialog { SheetNotes }
    components.common.DatePicker ++> components.board.TaskDialog { DatePicker }
    components.common.PriorityIcon ++> components.board.TaskDialog { PriorityIcon }
    components.common.glyphs ++> components.board.TaskDialog { ClockIcon }
    components.common.StepName ++> components.board.TaskDialog { StepName }
    components.ui.input ++> components.board.TaskDialog { Input }
    components.ui.select ++> components.board.TaskDialog {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    components.ui.sheet ++> components.board.TaskDialog {
        Sheet,
        SheetContent,
        SheetTitle,
        SheetDescription,
    }
    lib.dates ++> components.board.TaskDialog { todayIso, daysUntil }
    lib.run ++> components.board.TaskDialog { launch }
    constants ++> components.board.TaskDialog { BAD_PR, is_pr_link, STATUS_KIND }
    models ++> components.board.TaskDialog {
        Project,
        RepoView,
        StepView,
        RoleView,
        TaskRow,
        TaskView,
    }
    services.tasks.tasks ++> components.board.TaskDialog { GetTask }
    components.board.GitHubChip ++> components.board.TaskLine {
        GitHubChip,
        suggestsDone,
    }
    components.board.RowMove ++> components.board.TaskLine { RowMove }
    components.board.RowShell ++> components.board.TaskLine { RowShell }
    components.board.TaskCells ++> components.board.TaskLine { TaskCells, ROW_COLUMNS }
    components.board.TaskMetaLine ++> components.board.TaskLine { TaskMetaLine }
    components.board.TaskTitle ++> components.board.TaskLine { TaskTitle }
    components.board.taskFacts ++> components.board.TaskLine { alertLine }
    models ++> components.board.TaskLine { TaskRow }
    components.board.AiChip ++> components.board.TaskMetaLine { AiChip }
    components.board.GitHubChip ++> components.board.TaskMetaLine {
        GitHubChip,
        ghNumber,
    }
    components.board.taskFacts ++> components.board.TaskMetaLine { dateFact, isLate }
    components.common.glyphs ++> components.board.TaskMetaLine { ClockIcon }
    components.common.ProgressRing ++> components.board.TaskMetaLine { ChecklistCount }
    models ++> components.board.TaskMetaLine { TaskRow }
    components.common.PriorityIcon ++> components.board.TaskTitle { PriorityIcon }
    components.common.ProgressRing ++> components.board.TaskTitle { ChecklistCount }
    components.common.StepBadge ++> components.board.TaskTitle { StepIcon }
    models ++> components.board.TaskTitle { TaskRow }
    lib.dates ++> components.board.TravelLog { todayIso, daysUntil, prettyDay }
    models ++> components.board.TravelLog { LogEntry, LogPage }
    services.log.log ++> components.board.TravelLog { ListLogEntries }
    components.board.run.RunActions ++> components.board.run.CodingRun { RunActions }
    components.board.run.RunPanel ++> components.board.run.CodingRun { RunPanel }
    components.board.run.RunVerdict ++> components.board.run.CodingRun { RunVerdict }
    components.common.Markdown ++> components.board.run.RunVerdict { Markdown }
    models ++> components.board.run.RunVerdict { AgentRunView }
    components.common.AiMark ++> components.board.run.CodingRun { AiMark }
    components.common.Chevron ++> components.board.run.CodingRun { Chevron }
    components.common.Markdown ++> components.board.run.CodingRun { Markdown }
    lib.runs ++> components.board.run.CodingRun {
        codingStatus,
        codingLine,
        leadOf,
        stampAt,
    }
    components.board.run.AskCard ++> components.board.run.CodingRun { AskCard }
    components.board.run.AskDiff ++> components.board.run.AskCard { AskDiff }
    components.board.run.ToolGlyph ++> components.board.run.AskCard { ToolGlyph }
    components.ui.button ++> components.board.run.AskCard { Button }
    lib.failure ++> components.board.run.AskCard { failureOf, failureText }
    lib.run ++> components.board.run.AskCard { launch }
    lib.runs ++> components.board.run.AskCard { answerAsk, answerOf, askWord, askTitle }
    models ++> components.board.run.AskCard { AgentRunView }
    models ++> components.board.run.CodingRun { AgentRunView }
    components.ui.button ++> components.board.run.RunActions { Button }
    models ++> components.board.run.RunActions { AgentRunView }
    lib.runs ++> components.board.run.RunFacts { runFacts }
    models ++> components.board.run.RunFacts { AgentRunView }
    components.board.run.RunFacts ++> components.board.run.RunPanel { RunFacts }
    components.board.run.RunPlan ++> components.board.run.RunPanel { RunPlan }
    components.board.run.RunSteps ++> components.board.run.RunPanel { RunSteps }
    components.common.LoadFailed ++> components.board.run.RunPanel { StaleDataStrip }
    components.ui.skeleton ++> components.board.run.RunPanel { Skeleton }
    lib.failure ++> components.board.run.RunPanel { failureOf, failureText }
    lib.run ++> components.board.run.RunPanel { launch }
    lib.runs ++> components.board.run.RunPanel { eventsAfter, mergeEvents, planOf }
    models ++> components.board.run.RunPanel {
        AgentRunView,
        RunEventView,
        RunEventPage,
    }
    lib.runs ++> components.board.run.RunPlan { PlanEntry }
    components.board.run.ToolGlyph ++> components.board.run.RunStep { ToolGlyph }
    components.common.Markdown ++> components.board.run.RunStep { Markdown }
    lib.runs ++> components.board.run.RunStep { RunMoment }
    components.board.run.RunStep ++> components.board.run.RunSteps { RunStep }
    components.common.Markdown ++> components.board.run.RunSteps { Markdown }
    lib.runs ++> components.board.run.RunSteps { timeline, sameWords }
    models ++> components.board.run.RunSteps { AgentRunView, RunEventView }
    components.workspace.ConfirmDialog ++> components.board.sheet.DeleteTaskDialog {
        ConfirmDialog,
    }
    components.board.sheet.PropRow ++> components.board.sheet.IssueMaker { PropRow }
    components.common.glyphs ++> components.board.sheet.IssueMaker { Spinner }
    components.ui.button ++> components.board.sheet.IssueMaker { Button }
    components.ui.select ++> components.board.sheet.IssueMaker {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    models ++> components.board.sheet.IssueMaker { RepoView }
    components.board.sheet.PropRow ++> components.board.sheet.LinkRow {
        PropRow,
        GHOST_INPUT,
    }
    components.ui.input ++> components.board.sheet.LinkRow { Input }
    components.common.DatePicker ++> components.board.sheet.NewTaskChips { DatePicker }
    components.common.StepName ++> components.board.sheet.NewTaskChips { StepName }
    components.ui.select ++> components.board.sheet.NewTaskChips {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    models ++> components.board.sheet.NewTaskChips { Project }
    components.board.sheet.PropRow ++> components.board.sheet.NewTaskMore {
        PropRow,
        GHOST_INPUT,
        GHOST_DATE,
    }
    components.common.DatePicker ++> components.board.sheet.NewTaskMore { DatePicker }
    components.ui.input ++> components.board.sheet.NewTaskMore { Input }
    lib.run ++> components.board.sheet.SheetFamily { launch }
    models ++> components.board.sheet.SheetFamily { TaskRow }
    components.common.glyphs ++> components.board.sheet.SheetFooter { Spinner }
    components.ui.button ++> components.board.sheet.SheetFooter { Button }
    lib.run ++> components.board.sheet.SheetFooter { launch }
    components.board.MoveMenu ++> components.board.sheet.SheetHead { MoveMenu }
    components.common.CommandPalette ++> components.board.sheet.SheetHead { PageIcon }
    components.common.StepName ++> components.board.sheet.SheetHead { StepName }
    components.common.glyphs ++> components.board.sheet.SheetHead { Spinner }
    components.ui.dropdown_menu ++> components.board.sheet.SheetHead {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuItem,
        DropdownMenuSeparator,
    }
    components.common.Markdown ++> components.board.sheet.SheetNotes { Markdown }
    components.ui.button ++> components.board.sheet.SheetNotes { Button }
    components.ui.skeleton ++> components.board.sheet.SheetNotes { Skeleton }
    components.board.sheet.GrowText ++> components.board.sheet.SheetNotes { GrowText }
    lib.run ++> components.board.sheet.SheetNotes { launch }
    lib.dates ++> components.board.taskFacts { daysUntil, prettyDay, dueTone }
    models ++> components.board.taskFacts { TaskRow }
    components.common.CommandPalette ++> components.chrome.WorkspaceMenu { PageIcon }
    components.ui.dropdown_menu ++> components.chrome.WorkspaceMenu {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuItem,
        DropdownMenuLabel,
        DropdownMenuSeparator,
        DropdownMenuShortcut,
        DropdownMenuSub,
        DropdownMenuSubTrigger,
        DropdownMenuSubContent,
        DropdownMenuRadioGroup,
        DropdownMenuRadioItem,
    }
    lib.settings ++> components.chrome.WorkspaceMenu { openSettings }
    components.chrome.HelpItems ++> components.chrome.WorkspaceMenu {
        HelpItems,
        showKeys,
    }
    components.common.CommandPalette ++> components.chrome.HelpItems { PageIcon }
    components.ui.dropdown_menu ++> components.chrome.HelpItems {
        DropdownMenuItem,
        DropdownMenuShortcut,
    }
    constants ++> components.chrome.HelpItems { APP_VERSION, DOCS_URL, RELEASES_URL }
    lib.theme ++> components.chrome.WorkspaceMenu { THEME_CHOICES }
    lib.chat ++> components.chrome.ChromeEvents { CHAT_EVENT, CHAT_FLIP_EVENT }
    lib.settings ++> components.chrome.ChromeEvents { SETTINGS_EVENT }
    lib.run ++> components.chrome.ChromeEvents { launch }
    components.ui.dialog ++> components.chrome.KeyboardSheet {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
        DialogDescription,
    }
    lib.keys ++> components.chrome.KeyboardSheet {
        KEY_GROUPS,
        keyName,
        keySpoken,
        rowsOf,
    }
    components.chrome.WorkspaceMenu ++> components.chrome.PhoneHeader { WorkspaceMenu }
    components.chrome.Mark ++> components.chrome.PhoneHeader { Mark }
    components.chrome.PhoneProject ++> components.chrome.PhoneHeader { PhoneProject }
    components.chrome.SidebarProjects ++> components.chrome.PhoneHeader { SCOPED }
    components.common.CommandPalette ++> components.chrome.PhoneHeader { PageIcon }
    lib.keys ++> components.chrome.PhoneHeader { keyHint }
    components.common.ProjectLine ++> components.chrome.PhoneProject { ProjectLine }
    components.ui.skeleton ++> components.chrome.PhoneProject { Skeleton }
    lib.filters ++> components.chrome.PhoneProject { defaultProject }
    lib.project ++> components.chrome.PhoneProject { currentProject }
    lib.workspace ++> components.chrome.PhoneProject { cachedProjects, workspaceKnown }
    models ++> components.chrome.PhoneProject { Project }
    components.chrome.Mark ++> components.chrome.SetupBar { Mark }
    components.common.CommandPalette ++> components.chrome.SetupBar { PageIcon }
    lib.auth ++> components.chrome.Shortcuts { jacIsLoggedIn }
    lib.keys ++> components.chrome.Shortcuts { typingIn }
    lib.run ++> components.chrome.Shortcuts { launch }
    components.chrome.WorkspaceMenu ++> components.chrome.Sidebar { WorkspaceMenu }
    components.chrome.SidebarAi ++> components.chrome.Sidebar { SidebarAi }
    components.chrome.SidebarLink ++> components.chrome.Sidebar {
        SidebarLink,
        ITEM,
        ITEM_ON,
        ITEM_OFF,
    }
    components.chrome.SidebarProjects ++> components.chrome.Sidebar { SidebarProjects }
    components.chrome.GettingStarted ++> components.chrome.Sidebar { GettingStarted }
    components.chrome.GuideRow ++> components.chrome.GettingStarted { GuideRow }
    components.ui.button ++> components.chrome.GettingStarted { Button }
    lib.guide ++> components.chrome.GettingStarted {
        guideItems,
        guideOpen,
        openGuideItem,
        noteGuide,
    }
    lib.run ++> components.chrome.GettingStarted { launch }
    lib.workspace ++> components.chrome.GettingStarted { cachedView }
    lib.guide ++> components.chrome.GuideRow { GuideItem }
    lib.guide ++> components.chrome.HelpItems { guideItems, noteGuide }
    lib.run ++> components.chrome.HelpItems { launch }
    lib.workspace ++> components.chrome.HelpItems { cachedView }
    lib.settings ++> lib.guide { openSettings }
    lib.workspace ++> lib.guide { rememberGuide }
    services.workspace.workspace ++> lib.guide { NoteGuide }
    lib.guide ++> pages.flowlines { noteGuide }
    components.common.CommandPalette ++> components.chrome.Sidebar { PageIcon }
    lib.keys ++> components.chrome.Sidebar { keyHint }
    lib.settings ++> components.chrome.Sidebar { openSettings }
    components.chrome.SidebarLink ++> components.chrome.SidebarAi {
        ITEM,
        ITEM_ON,
        ITEM_OFF,
        isCurrent,
    }
    components.common.AiMark ++> components.chrome.SidebarAi { AiMark }
    lib.workspace ++> components.chrome.SidebarAi { cachedAiOpen }
    components.common.CommandPalette ++> components.chrome.SidebarLink { PageIcon }
    components.chrome.SidebarLink ++> components.chrome.SidebarProjects {
        ITEM,
        ITEM_ON,
        ITEM_OFF,
    }
    components.common.CommandPalette ++> components.chrome.SidebarProjects { PageIcon }
    components.common.ProjectDot ++> components.chrome.SidebarProjects {
        projectDot,
        projectTone,
    }
    lib.filters ++> components.chrome.SidebarProjects { defaultProject }
    lib.project ++> components.chrome.SidebarProjects { currentProject, pickProject }
    lib.workspace ++> components.chrome.SidebarProjects { cachedProjects }
    models ++> components.chrome.SidebarProjects { Project }
    components.chrome.SidebarLink ++> components.chrome.TabBar { isCurrent }
    components.common.AiMark ++> components.chrome.TabBar { AiMark }
    components.common.CommandPalette ++> components.chrome.TabBar { PageIcon }
    lib.keys ++> components.chrome.TabBar { keyHint }
    components.common.KindGlyph ++> components.chrome.Toasts { KindGlyph }
    components.common.glyphs ++> components.chrome.Toasts { WarnIcon }
    components.ui.toaster ++> components.chrome.Toasts { Toaster }
    components.common.glyphs ++> components.common.Busy { Spinner }
    components.common.StepName ++> components.common.CommandPalette { StepName }
    components.ui.dialog ++> components.common.CommandPalette {
        Dialog,
        DialogContent,
        DialogTitle,
    }
    constants ++> components.common.CommandPalette { STATUS_KIND }
    lib.session ++> components.common.CommandPalette { signOut }
    lib.chat ++> components.common.CommandPalette { openChat }
    lib.keys ++> components.common.CommandPalette { modKey, touchOnly }
    lib.run ++> components.common.CommandPalette { launch }
    lib.theme ++> components.common.CommandPalette { setThemePref, isDarkNow }
    models ++> components.common.CommandPalette { TaskRow, StepView, TaskPage }
    services.flowlines.flowlines ++> components.common.CommandPalette { GetFlowLine }
    services.tasks.tasks ++> components.common.CommandPalette { ListTasks }
    components.ui.button ++> components.common.DatePicker { Button }
    components.ui.dropdown_menu ++> components.common.DatePicker {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
    }
    lib.run ++> components.common.DatePicker { launch }
    components.common.glyphs ++> components.common.ErrorNote { WarnIcon }
    components.common.ErrorNote ++> components.common.FilterSets { ErrorNote }
    components.common.glyphs ++> components.common.FilterSets { Spinner }
    components.ui.button ++> components.common.FilterSets { Button }
    components.ui.dialog ++> components.common.FilterSets {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
        DialogDescription,
        DialogFooter,
    }
    components.ui.dropdown_menu ++> components.common.FilterSets {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuLabel,
        DropdownMenuRadioGroup,
        DropdownMenuRadioItem,
        DropdownMenuItem,
        DropdownMenuSeparator,
    }
    components.ui.input ++> components.common.FilterSets { Input }
    components.workspace.ConfirmDialog ++> components.common.FilterSets {
        ConfirmDialog,
    }
    lib.filters ++> components.common.FilterSets { filterKey, filterSummary }
    lib.run ++> components.common.FilterSets { launch }
    lib.workspace ++> components.common.FilterSets { forgetWorkspace }
    models ++> components.common.FilterSets { FilterSetView }
    services.filters.filters ++> components.common.FilterSets {
        SaveFilterSet,
        DeleteFilterSet,
    }
    components.common.LineStep ++> components.common.LineBar { LineStep }
    components.common.StepStrip ++> components.common.LineBar { StepStrip }
    lib.strip ++> components.common.LineBar { watchStrip, showItem }
    components.common.StepBadge ++> components.common.LineStep { StepIcon }
    components.common.glyphs ++> components.common.LoadFailed {
        WarnIcon,
        OfflineIcon,
        Spinner,
    }
    components.ui.button ++> components.common.LoadFailed { Button }
    lib.failure ++> components.common.LoadFailed { failureText, offersWayOut }
    lib.run ++> components.common.LoadFailed { launch }
    lib.session ++> components.common.LoadFailed { forgetMe, checkSession }
    lib.utils ++> components.common.Markdown { cn }
    lib.workspace ++> components.common.ProjectDot { cachedProjects }
    models ++> components.common.ProjectDot { Project }
    components.common.ProjectLine ++> components.common.ProjectHead { ProjectLine }
    components.chat.ChatButton ++> components.common.ProjectHead { ChatButton }
    models ++> components.common.ProjectHead { Project }
    components.common.Chevron ++> components.common.ProjectLine { Chevron }
    components.common.ProjectDot ++> components.common.ProjectLine {
        ProjectDot,
        projectTone,
    }
    components.ui.dropdown_menu ++> components.common.ProjectLine {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuRadioGroup,
        DropdownMenuRadioItem,
    }
    lib.project ++> components.common.ProjectLine { pickProject }
    models ++> components.common.ProjectLine { Project }
    components.common.KindGlyph ++> components.common.StepBadge { KindGlyph }
    components.common.LineStep ++> components.common.StepPick { loadShare }
    components.common.StepBadge ++> components.common.StepPick { StepIcon }
    components.ui.dropdown_menu ++> components.common.StepPick { DropdownMenuItem }
    components.common.LineStep ++> components.common.StepStrip { loadShare }
    components.common.StepPick ++> components.common.StepStrip { StepPick }
    components.ui.dropdown_menu ++> components.common.StepStrip {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
    }
    components.dashboard.BurnUpPlot ++> components.dashboard.BurnUpChart { BurnUpPlot }
    components.dashboard.ChartAxes ++> components.dashboard.BurnUpChart {
        niceTop,
        YAxis,
        Gridlines,
        XLabels,
    }
    components.dashboard.ChartTip ++> components.dashboard.BurnUpChart {
        SeriesKey,
        ChartTip,
    }
    components.dashboard.Panel ++> components.dashboard.BurnUpChart { Panel }
    components.dashboard.ChartTip ++> components.dashboard.BurnUpPlot { colX }
    components.dashboard.ChartTip ++> components.dashboard.DayChart { ChartTip }
    components.common.KindGlyph ++> components.dashboard.FirstRun { KindGlyph }
    components.dashboard.Panel ++> components.dashboard.FirstRun { Panel }
    components.ui.button ++> components.dashboard.FirstRun { Button }
    components.ui.skeleton ++> components.dashboard.Headline { Skeleton }
    components.ui.select ++> components.dashboard.HistoryFilters {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    components.dashboard.NeedsRow ++> components.dashboard.NeedsGroup { NeedsRow }
    components.common.glyphs ++> components.dashboard.NeedsRow { ClockIcon }
    components.common.StepBadge ++> components.dashboard.NeedsRow { StepIcon }
    components.dashboard.NeedsGroup ++> components.dashboard.NeedsYou { NeedsGroup }
    components.dashboard.Panel ++> components.dashboard.NeedsYou { Panel, PANEL_LINK }
    components.ui.skeleton ++> components.dashboard.NeedsYou { Skeleton }
    components.common.Busy ++> components.dashboard.OverTime { Busy }
    components.common.LoadFailed ++> components.dashboard.OverTime { LoadFailed }
    components.dashboard.BurnUpChart ++> components.dashboard.OverTime { BurnUpChart }
    components.dashboard.HistoryTable ++> components.dashboard.OverTime { HistoryTable }
    components.dashboard.Panel ++> components.dashboard.OverTime { Panel }
    components.dashboard.figureRows ++> components.dashboard.OverTime {
        dataFrom,
        fromWeek,
    }
    components.ui.skeleton ++> components.dashboard.OverTime { Skeleton }
    lib.dates ++> components.dashboard.OverTime { prettyDay }
    components.dashboard.Spark ++> components.dashboard.OverviewFigures { Spark }
    components.dashboard.figureRows ++> components.dashboard.OverviewFigures {
        plainFigure,
    }
    components.ui.skeleton ++> components.dashboard.OverviewFigures { Skeleton }
    components.dashboard.Panel ++> components.dashboard.ProjectBars { Panel, EmptyLine }
    components.dashboard.ProjectRow ++> components.dashboard.ProjectBars {
        ProjectRow,
        ProjectLegend,
    }
    components.ui.skeleton ++> components.dashboard.ProjectBars { Skeleton }
    lib.settings ++> components.dashboard.ProjectBars { NEW_PROJECT_LINK }
    components.dashboard.DayChart ++> components.dashboard.ThroughputChart { DayChart }
    components.dashboard.Panel ++> components.dashboard.ThroughputChart { Panel }
    components.ui.skeleton ++> components.dashboard.ThroughputChart { Skeleton }
    lib.dates ++> components.dashboard.figureRows { daysUntil }
    models ++> components.dashboard.figureRows { TaskRow }
    constants ++> components.dashboard.needsRows { STATUS_KIND, KIND_COLORS }
    lib.dates ++> components.dashboard.needsRows { daysUntil, prettyDay }
    models ++> components.dashboard.needsRows { StepView, TaskRow }
    services.insights.insights ++> components.dashboard.needsRows {
        ReviewItem,
        BlockedItem,
    }
    components.flowlines.EdgeFacts ++> components.flowlines.EdgeChip { EdgeFacts }
    components.ui.button ++> components.flowlines.EmptyFlowLine { Button }
    lib.run ++> components.flowlines.EmptyFlowLine { launch }
    components.flowlines.geometry ++> components.flowlines.EdgeChip { CHIP_H }
    components.ui.popover ++> components.flowlines.EdgeChip {
        Popover,
        PopoverTrigger,
        PopoverContent,
    }
    components.flowlines.EdgeChip ++> components.flowlines.FlowCanvas { EdgeChip }
    components.flowlines.LaneLabels ++> components.flowlines.FlowCanvas { LaneLabels }
    components.flowlines.StepNode ++> components.flowlines.FlowCanvas { StepNode }
    components.flowlines.geometry ++> components.flowlines.FlowCanvas {
        CHIP_H,
        CHIP_PAD_X,
        detailOf,
        nodeTitles,
        placeChips,
    }
    components.flowlines.kinds ++> components.flowlines.FlowCanvas {
        DOT_FILL,
        CARRY_LABEL,
        colorKey,
        triggerNote,
        nodeCount,
    }
    components.flowlines.lanes ++> components.flowlines.FlowCanvas {
        LANE_LABEL_W,
        laneRects,
        laneWires,
    }
    components.flowlines.measure ++> components.flowlines.FlowCanvas {
        textWidth,
        clearMeasure,
        CHIP_FONT,
        NAME_FONT,
        META_FONT,
    }
    lib.run ++> components.flowlines.FlowCanvas { launch }
    models ++> components.flowlines.FlowCanvas { StepView }
    components.flowlines.LineWires ++> components.flowlines.FlowLine { LineWires }
    components.flowlines.Station ++> components.flowlines.FlowLine { Station }
    components.flowlines.lineunits ++> components.flowlines.FlowLine {
        lineUnits,
        wireLooks,
    }
    components.flowlines.lineplan ++> components.flowlines.FlowLine { linePlan }
    components.flowlines.measure ++> components.flowlines.FlowLine { clearMeasure }
    lib.run ++> components.flowlines.FlowLine { launch }
    models ++> components.flowlines.FlowLine { StepView }
    components.flowlines.EdgeChip ++> components.flowlines.LineWires { EdgeChip }
    components.flowlines.kinds ++> components.flowlines.lineunits {
        CARRY_LABEL,
        triggerNote,
        stationMeta,
    }
    components.flowlines.lineplan ++> components.flowlines.lineunits { MARK_HALF }
    components.flowlines.measure ++> components.flowlines.lineunits {
        textWidth,
        CHIP_FONT,
        NAME_FONT,
        META_FONT,
    }
    models ++> components.flowlines.lineunits { StepView }
    components.common.KindGlyph ++> components.flowlines.FlowKey { KindGlyph }
    components.common.glyphs ++> components.flowlines.FlowKey { WarnIcon }
    components.flowlines.kinds ++> components.flowlines.FlowKey {
        KIND_LABEL,
        KIND_TONE,
    }
    components.ui.skeleton ++> components.flowlines.FlowSkeleton { Skeleton }
    components.common.glyphs ++> components.common.SetByFlowline { LockIcon }
    components.common.SetByFlowline ++> components.flowlines.FlowToolbar {
        SetByFlowline,
    }
    components.flowlines.ViewSwitches ++> components.flowlines.FlowToolbar {
        ViewSwitches,
    }
    components.flowlines.ZoomControls ++> components.flowlines.FlowToolbar {
        ZoomControls,
    }
    lib.run ++> components.flowlines.FlowToolbar { launch }
    components.flowlines.lanes ++> components.flowlines.LaneLabels { LANE_LABEL_W }
    lib.run ++> components.flowlines.LaneLabels { launch }
    components.flowlines.kinds ++> components.flowlines.NodeMeta {
        ownerWord,
        nodeCount,
    }
    models ++> components.flowlines.NodeMeta { StepView }
    components.common.AiMark ++> components.flowlines.StepAiCard { AiMark }
    components.flowlines.StationMark ++> components.flowlines.Station { StationMark }
    components.flowlines.kinds ++> components.flowlines.Station {
        colorKey,
        ownerWord,
        nodeCount,
        stationMeta,
    }
    lib.run ++> components.flowlines.Station { launch }
    models ++> components.flowlines.Station { StepView }
    components.common.StepBadge ++> components.flowlines.StationMark { stepIcon }
    components.flowlines.kinds ++> components.flowlines.StepFacts {
        KIND_LABEL,
        ownerWord,
        ruleWords,
    }
    models ++> components.flowlines.StepFacts { StepView }
    components.flowlines.StepListRow ++> components.flowlines.StepList { StepListRow }
    components.flowlines.kinds ++> components.flowlines.StepList {
        CARRY_LABEL,
        triggerNote,
    }
    models ++> components.flowlines.StepList { StepView }
    components.common.StepBadge ++> components.flowlines.StepListRow { StepBadge }
    components.flowlines.CountChip ++> components.flowlines.StepListRow { CountChip }
    components.flowlines.kinds ++> components.flowlines.StepListRow {
        colorKey,
        sentence,
    }
    lib.run ++> components.flowlines.StepListRow { launch }
    models ++> components.flowlines.StepListRow { StepView }
    components.common.StepBadge ++> components.flowlines.StepNode { StepIcon }
    components.flowlines.NodeMeta ++> components.flowlines.StepNode { NodeMeta }
    components.flowlines.NodeTitles ++> components.flowlines.StepNode { NodeTitles }
    components.flowlines.kinds ++> components.flowlines.StepNode { colorKey }
    lib.run ++> components.flowlines.StepNode { launch }
    models ++> components.flowlines.StepNode { StepView }
    components.common.StepBadge ++> components.flowlines.StepSheetHead { StepIcon }
    components.ui.button ++> components.flowlines.StepSheetHead { Button }
    components.flowlines.kinds ++> components.flowlines.StepSheetHead { colorKey }
    lib.run ++> components.flowlines.StepSheetHead { launch }
    models ++> components.flowlines.StepSheetHead { StepView }
    components.flowlines.StepTaskRow ++> components.flowlines.StepTaskList {
        StepTaskRow,
    }
    components.ui.skeleton ++> components.flowlines.StepTaskList { Skeleton }
    lib.run ++> components.flowlines.StepTaskList { launch }
    models ++> components.flowlines.StepTaskList { TaskRow }
    components.common.glyphs ++> components.flowlines.StepTaskRow { ClockIcon }
    components.common.PriorityIcon ++> components.flowlines.StepTaskRow { PriorityIcon }
    lib.dates ++> components.flowlines.StepTaskRow { dueTone, dueLabel, prettyDay }
    lib.run ++> components.flowlines.StepTaskRow { launch }
    models ++> components.flowlines.StepTaskRow { TaskRow }
    components.flowlines.StepAiCard ++> components.flowlines.StepTasksPanel {
        StepAiCard,
    }
    components.flowlines.StepFacts ++> components.flowlines.StepTasksPanel { StepFacts }
    components.flowlines.StepSheetHead ++> components.flowlines.StepTasksPanel {
        StepSheetHead,
    }
    components.flowlines.StepTaskList ++> components.flowlines.StepTasksPanel {
        StepTaskList,
    }
    components.flowlines.kinds ++> components.flowlines.StepTasksPanel { sentence }
    lib.dates ++> components.flowlines.StepTasksPanel { todayIso }
    models ++> components.flowlines.StepTasksPanel { StepView, TaskRow }
    components.flowlines.controls ++> components.flowlines.ViewSwitches { Segmented }
    components.ui.skeleton ++> components.flowlines.ZoomControls { Skeleton }
    lib.run ++> components.flowlines.ZoomControls { launch }
    lib.run ++> components.flowlines.controls { launch }
    models ++> components.flowlines.geometry { StepView }
    models ++> components.flowlines.lineplan { StepView }
    constants ++> components.flowlines.kinds { is_pr_link }
    models ++> components.flowlines.kinds { StepView }
    components.flowlines.geometry ++> components.flowlines.lanes {
        NODE_W,
        MIN_NODE_W,
        MAX_NODE_W,
        DETAIL_LOW,
        CHIP_H,
        detailOf,
        nodeTitles,
        nodeHeight,
        polySamples,
    }
    models ++> components.flowlines.lanes { StepView, RoleView }
    components.ui.switch ++> components.github.AutomationRow { Switch }
    components.common.glyphs ++> components.github.ConnectCard { Spinner }
    components.ui.button ++> components.github.ConnectCard { Button }
    components.workspace.icons ++> components.github.ConnectCard { IconGithub }
    components.github.ConnectScopes ++> components.github.ConnectCard { ConnectScopes }
    components.workspace.icons ++> components.github.ConnectScopes {
        IconCheck,
        IconLock,
    }
    components.common.glyphs ++> components.github.ContentsNote { LockIcon }
    components.common.StepName ++> components.github.IssueImportTable { StepName }
    components.common.glyphs ++> components.github.IssueImportTable { Spinner }
    components.ui.button ++> components.github.IssueImportTable { Button }
    components.ui.checkbox ++> components.github.IssueImportTable { Checkbox }
    components.ui.select ++> components.github.IssueImportTable {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    components.ui.skeleton ++> components.github.IssueImportTable { Skeleton }
    components.workspace.icons ++> components.github.IssueImportTable { IconExternal }
    models ++> components.github.IssueImportTable { Project, StepView, GhIssueRow }
    components.common.glyphs ++> components.github.PrTable { Spinner }
    components.ui.button ++> components.github.PrTable { Button }
    components.ui.skeleton ++> components.github.PrTable { Skeleton }
    components.workspace.icons ++> components.github.PrTable { IconExternal }
    models ++> components.github.PrTable { GhPrRow }
    components.common.glyphs ++> components.github.ReconnectBanner { Spinner, WarnIcon }
    components.ui.button ++> components.github.ReconnectBanner { Button }
    components.common.glyphs ++> components.github.RepoPicker { Spinner }
    components.ui.button ++> components.github.RepoPicker { Button }
    components.ui.dialog ++> components.github.RepoPicker {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
    }
    components.ui.input ++> components.github.RepoPicker { Input }
    components.ui.label ++> components.github.RepoPicker { Label }
    components.ui.select ++> components.github.RepoPicker {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    components.ui.skeleton ++> components.github.RepoPicker { Skeleton }
    components.workspace.icons ++> components.github.RepoPicker { IconCheck }
    lib.run ++> components.github.RepoPicker { launch }
    models ++> components.github.RepoPicker { Project, GhRepoRow }
    components.ui.button ++> components.github.RepoRail { Button }
    components.ui.skeleton ++> components.github.RepoRail { Skeleton }
    components.workspace.icons ++> components.github.RepoRail { IconPlus }
    models ++> components.github.RepoRail { RepoView }
    components.landing.PrimaryCta ++> components.landing.Hero { PrimaryCta }
    components.landing.PhoneShot ++> components.landing.Hero { PhoneShot }
    components.landing.BoardShot ++> components.landing.Hero { BoardShot }
    components.ui.button ++> components.landing.Hero { Button }
    components.common.StepBadge ++> components.landing.PhoneShot { StepIcon }
    components.common.AiMark ++> components.landing.PhoneShot { AiMark }
    components.landing.shotData ++> components.landing.PhoneShot {
        ShotRow,
        SHOT_STEPS,
        SHOT_ROWS,
    }
    components.ui.button ++> components.landing.PrimaryCta { Button }
    components.landing.SiteMenu ++> components.landing.SiteFooter { REPO_URL }
    constants ++> components.landing.SiteFooter { DOCS_URL }
    components.landing.Wordmark ++> components.landing.SiteFooter { RouteMark }
    components.landing.SiteMenu ++> components.landing.SiteNav { SiteMenu, SECTIONS }
    constants ++> components.landing.SiteNav { DOCS_URL }
    constants ++> components.landing.SiteMenu { DOCS_URL }
    components.landing.Wordmark ++> components.landing.SiteNav { Wordmark }
    components.ui.button ++> components.landing.SiteNav { Button }
    components.projects.ProjectDialog ++> components.projects.NewProject {
        ProjectDialog,
    }
    lib.run ++> components.projects.NewProject { launch }
    lib.utils ++> components.projects.NewProject { normalizeRepoInput }
    lib.workspace ++> components.projects.NewProject { forgetWorkspace, loadWorkspace }
    services.projects.projects ++> components.projects.NewProject { SaveProject }
    services.roster.roster ++> components.projects.NewProject { AddRepo }
    components.common.glyphs ++> components.projects.ProjectDialog { Spinner }
    components.ui.switch ++> components.projects.OnItsOwn { Switch }
    lib.run ++> components.projects.OnItsOwn { launch }
    lib.workspace ++> components.projects.OnItsOwn { forgetWorkspace }
    services.projects.projects ++> components.projects.OnItsOwn { SetOnItsOwn }
    components.ui.button ++> components.projects.ProjectRepos { Button }
    lib.run ++> components.projects.ProjectRepos { launch }
    models ++> components.projects.ProjectRepos { RepoView }
    components.ui.button ++> components.projects.ProjectDialog { Button }
    components.ui.dialog ++> components.projects.ProjectDialog {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
        DialogFooter,
    }
    components.ui.input ++> components.projects.ProjectDialog { Input }
    components.ui.label ++> components.projects.ProjectDialog { Label }
    components.ui.textarea ++> components.projects.ProjectDialog { Textarea }
    lib.run ++> components.projects.ProjectDialog { launch }
    components.ui.skeleton ++> components.projects.ProjectTable { Skeleton }
    models ++> components.projects.ProjectTable { Project, RepoView }
    components.ui.button ++> components.projects.ProjectTable { Button }
    components.common.glyphs ++> components.roadmap.AgendaRow { ClockIcon }
    components.common.StepBadge ++> components.roadmap.AgendaRow { StepIcon }
    components.roadmap.WeekBar ++> components.roadmap.AgendaRow { WeekBar }
    components.roadmap.agenda ++> components.roadmap.AgendaRow { whenOf }
    lib.dates ++> components.roadmap.AgendaRow { prettyDay, dueTone, dueLabel }
    models ++> components.roadmap.AgendaRow { TaskRow }
    components.ui.skeleton ++> components.roadmap.AgendaSkeleton { Skeleton }
    lib.session ++> components.roadmap.AgendaSkeleton { ROADMAP_SHAPE_KEY }
    components.roadmap.AgendaRow ++> components.roadmap.AgendaWeek { AgendaRow }
    components.roadmap.agenda ++> components.roadmap.AgendaWeek { LATE_KEY }
    components.roadmap.AgendaSkeleton ++> components.roadmap.RoadmapAgenda {
        AgendaSkeleton,
    }
    components.roadmap.AgendaWeek ++> components.roadmap.RoadmapAgenda { AgendaWeek }
    components.roadmap.agenda ++> components.roadmap.RoadmapAgenda { partsOf }
    lib.session ++> components.roadmap.RoadmapAgenda { ROADMAP_SHAPE_KEY }
    components.roadmap.LabelCell ++> components.roadmap.RoadmapAxis {
        LabelCell,
        LABEL_OFFSET,
    }
    components.roadmap.span ++> components.roadmap.RoadmapAxis {
        dayNumber,
        isoOfDay,
        ticksOf,
        pct,
    }
    lib.dates ++> components.roadmap.RoadmapAxis { prettyDay }
    components.roadmap.span ++> components.roadmap.RoadmapBar { spanStyle, dayNumber }
    components.ui.button ++> components.roadmap.RoadmapEmpty { Button }
    lib.settings ++> components.roadmap.RoadmapEmpty { NEW_PROJECT_LINK }
    components.common.StepBadge ++> components.roadmap.RoadmapGroup { StepIcon }
    components.roadmap.RoadmapRow ++> components.roadmap.RoadmapGroup { RoadmapRow }
    components.roadmap.LabelCell ++> components.roadmap.RoadmapRow { LabelCell }
    components.roadmap.RoadmapBar ++> components.roadmap.RoadmapRow { RoadmapBar }
    components.roadmap.TodayMark ++> components.roadmap.RoadmapRow { TodayMark }
    lib.dates ++> components.roadmap.RoadmapRow {
        prettyDay,
        dueTone,
        dueLabel,
        daysUntil,
    }
    models ++> components.roadmap.RoadmapRow { TaskRow }
    components.roadmap.LabelCell ++> components.roadmap.RoadmapSkeleton { LabelCell }
    components.ui.skeleton ++> components.roadmap.RoadmapSkeleton { Skeleton }
    lib.session ++> components.roadmap.RoadmapSkeleton { ROADMAP_SHAPE_KEY }
    components.common.Busy ++> components.roadmap.RoadmapToolbar { Busy }
    components.common.Chevron ++> components.roadmap.RoadmapToolbar { Chevron }
    components.flowlines.controls ++> components.roadmap.RoadmapToolbar { Segmented }
    components.ui.button ++> components.roadmap.RoadmapToolbar { Button }
    components.roadmap.RoadmapAxis ++> components.roadmap.Timeline {
        RoadmapAxis,
        WeekLines,
    }
    components.roadmap.barFit ++> components.roadmap.Timeline { watchBars }
    components.roadmap.RoadmapGroup ++> components.roadmap.Timeline { RoadmapGroup }
    components.roadmap.RoadmapSkeleton ++> components.roadmap.Timeline {
        RoadmapSkeleton,
    }
    components.roadmap.span ++> components.roadmap.Timeline {
        dayNumber,
        isoOfDay,
        ticksOf,
    }
    lib.session ++> components.roadmap.Timeline { ROADMAP_SHAPE_KEY }
    components.roadmap.span ++> components.roadmap.WeekBar { dayNumber }
    components.roadmap.span ++> components.roadmap.agenda {
        dayNumber,
        shiftIso,
        mondayOf,
    }
    lib.dates ++> components.roadmap.agenda { prettyDay, dueTone }
    models ++> components.roadmap.agenda { TaskRow }
    components.setup.SetupStepper ++> components.setup.SetupCard { SetupStepper }
    components.setup.SetupSteps ++> components.setup.SetupCard { SetupSteps }
    models ++> components.setup.SetupCard { StepView }
    components.common.glyphs ++> components.setup.WorkspaceStep { Spinner }
    components.setup.SetupParts ++> components.setup.WorkspaceStep {
        StepTitle,
        SetupField,
        SaveError,
    }
    components.ui.button ++> components.setup.WorkspaceStep { Button }
    components.common.glyphs ++> components.setup.StepFoot { Spinner }
    components.ui.button ++> components.setup.StepFoot { Button }
    lib.run ++> components.setup.StepFoot { launch }
    lib.run ++> components.setup.GithubStep { launch }
    lib.run ++> components.setup.AgentsStep { launch }
    lib.run ++> components.setup.TestsStep { launch }
    components.setup.GithubView ++> components.setup.GithubStep { GithubView }
    lib.setup ++> components.setup.GithubStep {
        INSTALL_BACK,
        installFromAddress,
        listRepos,
        linkRepo,
    }
    lib.workspace ++> components.setup.GithubStep { loadWorkspace }
    services.github.github ++> components.setup.GithubStep { StartGithubInstall }
    components.setup.GithubPick ++> components.setup.GithubView { GithubPick }
    components.setup.SetupParts ++> components.setup.GithubView { StepTitle, SaveError }
    components.setup.StepFoot ++> components.setup.GithubView { StepFoot }
    components.ui.skeleton ++> components.setup.GithubView { Skeleton }
    components.ui.switch ++> components.setup.GithubPick { Switch }
    components.common.ErrorNote ++> components.setup.AgentsStep { ErrorNote }
    components.setup.AgentsKey ++> components.setup.AgentsStep { AgentsKey }
    components.setup.SetupParts ++> components.setup.AgentsStep { StepTitle }
    components.setup.StepFoot ++> components.setup.AgentsStep { StepFoot }
    components.ui.skeleton ++> components.setup.AgentsStep { Skeleton }
    constants ++> components.setup.AgentsStep { ACP_AGENTS }
    lib.agents ++> components.setup.AgentsStep { agentsState, agentsWords }
    lib.runs ++> components.setup.AgentsStep { codingAgent }
    lib.workspace ++> components.setup.AgentsStep { forgetWorkspace }
    models ++> components.setup.AgentsStep { AiKeys }
    services.agents.agents ++> components.setup.AgentsStep { GetAiSettings }
    services.agents.keys ++> components.setup.AgentsStep { ListAiKeys, StartAgents }
    components.agents.KeyField ++> components.setup.AgentsKey { KeyField }
    components.agents.RunnerTabs ++> components.setup.AgentsKey { RunnerTabs }
    components.ai.WhatIsSent ++> components.setup.AgentsKey { WhatIsSent }
    components.ui.button ++> components.setup.AgentsKey { Button }
    lib.agents ++> components.setup.AgentsKey {
        makerOf,
        keyOf,
        chatNote,
        keyTerms,
        editTerms,
    }
    lib.run ++> components.setup.AgentsKey { launch }
    models ++> components.setup.AgentsKey { AiKeys }
    components.setup.SetupParts ++> components.setup.TestsStep { StepTitle, SetupField }
    components.setup.StepFoot ++> components.setup.TestsStep { StepFoot }
    components.ui.skeleton ++> components.setup.TestsStep { Skeleton }
    lib.setup ++> components.setup.TestsStep { saveTests }
    lib.workspace ++> components.setup.TestsStep { loadWorkspace }
    models ++> components.setup.TestsStep { AgentView }
    services.agents.crew ++> components.setup.TestsStep { ListAgents }
    lib.agents ++> lib.setup { commandLines, commandsProblem, saveAgentEdits }
    lib.run ++> lib.setup { promised }
    models ++> lib.setup { AgentView }
    lib.workspace ++> lib.setup { forgetWorkspace }
    services.github.github ++> lib.setup {
        CompleteGithubInstall,
        ListGithubRepos,
        SetRepoAutoSync,
        SyncGithub,
    }
    services.roster.roster ++> lib.setup { AddRepo }
    components.common.glyphs ++> components.setup.SetupParts { WarnIcon }
    components.ui.input ++> components.setup.SetupParts { Input }
    components.ui.label ++> components.setup.SetupParts { Label }
    components.common.SetByFlowline ++> components.setup.SetupSteps { SetByFlowline }
    components.common.StepBadge ++> components.setup.SetupSteps { StepIcon }
    components.flowlines.lineplan ++> components.setup.SetupSteps { sideHosts }
    models ++> components.setup.SetupSteps { StepView }
    lib.utils ++> components.ui.badge { cn }
    lib.utils ++> components.ui.button { cn }
    lib.utils ++> components.ui.card { cn }
    lib.utils ++> components.ui.checkbox { cn }
    components.ui.button ++> components.ui.dialog { buttonVariants }
    lib.utils ++> components.ui.dialog { cn }
    lib.utils ++> components.ui.dropdown_menu { cn }
    lib.utils ++> components.ui.input { cn }
    lib.utils ++> components.ui.label { cn }
    lib.utils ++> components.ui.popover { cn }
    lib.utils ++> components.ui.select { cn }
    lib.utils ++> components.ui.separator { cn }
    components.ui.button ++> components.ui.sheet { Button }
    lib.utils ++> components.ui.sheet { cn }
    lib.utils ++> components.ui.skeleton { cn }
    lib.utils ++> components.ui.switch { cn }
    lib.utils ++> components.ui.table { cn }
    lib.utils ++> components.ui.tabs { cn }
    lib.utils ++> components.ui.textarea { cn }
    components.workspace.icons ++> components.workspace.AddRow { IconPlus }
    components.common.glyphs ++> components.workspace.ConfirmDialog { Spinner }
    components.ui.button ++> components.workspace.ConfirmDialog { Button }
    components.ui.dialog ++> components.workspace.ConfirmDialog {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
        DialogDescription,
        DialogFooter,
    }
    components.ui.button ++> components.workspace.CopyLine { Button }
    components.ui.skeleton ++> components.workspace.GithubFrame { Skeleton }
    components.workspace.SectionPanel ++> components.workspace.GithubFrame { FLUSH }
    lib.session ++> components.workspace.GithubFrame { GITHUB_KEY }
    components.ui.button ++> components.workspace.GithubHead { Button }
    components.workspace.icons ++> components.workspace.GithubHead { IconSync }
    components.workspace.GithubMenu ++> components.workspace.GithubHead { GithubMenu }
    components.ui.select ++> components.workspace.GithubListBar {
        Select,
        SelectTrigger,
        SelectValue,
        SelectContent,
        SelectItem,
    }
    components.ui.button ++> components.workspace.GithubMenu { Button }
    components.ui.dropdown_menu ++> components.workspace.GithubMenu {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuItem,
        DropdownMenuSeparator,
    }
    components.workspace.icons ++> components.workspace.GithubMenu { IconMore }
    components.ui.button ++> components.workspace.GithubNoRepo { Button }
    components.workspace.icons ++> components.workspace.GithubNoRepo { IconPlus }
    components.ui.button ++> components.workspace.GithubRepoCard { Button }
    models ++> components.workspace.GithubRepoCard { RepoView }
    components.ui.button ++> components.workspace.GithubRepoList { Button }
    components.workspace.GithubRepoCard ++> components.workspace.GithubRepoList {
        GithubRepoCard,
    }
    components.workspace.icons ++> components.workspace.GithubRepoList { IconPlus }
    models ++> components.workspace.GithubRepoList { RepoView }
    components.ui.input ++> components.workspace.GithubSearchBox { Input }
    components.workspace.icons ++> components.workspace.GithubSearchBox {
        IconSearch,
        IconX,
    }
    lib.run ++> components.workspace.GithubSearchBox { launch }
    components.common.Chevron ++> components.workspace.GithubSection { Chevron }
    components.common.Reveal ++> components.workspace.GithubSection { Reveal }
    components.github.ConnectCard ++> components.workspace.GithubSection { ConnectCard }
    components.github.ContentsNote ++> components.workspace.GithubSection {
        ContentsNote,
    }
    components.github.IssueImportTable ++> components.workspace.GithubSection {
        IssueImportTable,
    }
    components.github.PrTable ++> components.workspace.GithubSection { PrTable }
    components.github.ReconnectBanner ++> components.workspace.GithubSection {
        ReconnectBanner,
    }
    components.github.RepoPicker ++> components.workspace.GithubSection { RepoPicker }
    components.github.RepoRail ++> components.workspace.GithubSection { RepoRail }
    components.ui.button ++> components.workspace.GithubSection { Button }
    components.workspace.ConfirmDialog ++> components.workspace.GithubSection {
        ConfirmDialog,
    }
    components.workspace.GithubFrame ++> components.workspace.GithubSection {
        GithubFrame,
    }
    components.workspace.GithubHead ++> components.workspace.GithubSection {
        GithubConnNote,
        GithubConnActions,
        GithubConnBar,
    }
    components.workspace.GithubListBar ++> components.workspace.GithubSection {
        GithubListBar,
    }
    components.workspace.GithubNoRepo ++> components.workspace.GithubSection {
        GithubNoRepo,
    }
    components.workspace.GithubRepoList ++> components.workspace.GithubSection {
        GithubRepoList,
    }
    components.workspace.GithubSearchBox ++> components.workspace.GithubSection {
        GithubSearchBox,
    }
    components.workspace.SectionPanel ++> components.workspace.GithubSection {
        SectionPanel,
        FLUSH,
    }
    components.workspace.icons ++> components.workspace.GithubSection { IconGithub }
    lib.run ++> components.workspace.GithubSection { launch, promised }
    lib.session ++> components.workspace.GithubSection { GITHUB_KEY }
    lib.workspace ++> components.workspace.GithubSection {
        loadWorkspace,
        forgetWorkspace,
    }
    models ++> components.workspace.GithubSection {
        Project,
        RepoView,
        StepView,
        GithubConnectionView,
        GhRepoRow,
        GhIssueRow,
        GhPrRow,
    }
    services.github.github ++> components.workspace.GithubSection {
        GithubStatus,
        StartGithubInstall,
        CompleteGithubInstall,
        DisconnectGithub,
        ListGithubRepos,
        ListRepoIssues,
        ListRepoPulls,
        SearchRepoItems,
        ImportIssues,
        SyncGithub,
    }
    services.roster.roster ++> components.workspace.GithubSection { ListRepos, AddRepo }
    components.ui.skeleton ++> components.workspace.McpSection { Skeleton }
    components.workspace.AddRow ++> components.workspace.McpSection { AddRow }
    components.workspace.ConfirmDialog ++> components.workspace.McpSection {
        ConfirmDialog,
    }
    components.workspace.CopyLine ++> components.workspace.McpSection { CopyLine }
    components.workspace.McpTokenDialog ++> components.workspace.McpSection {
        McpTokenDialog,
    }
    components.workspace.McpTokenRow ++> components.workspace.McpSection { McpTokenRow }
    components.workspace.SectionPanel ++> components.workspace.McpSection {
        SectionPanel,
    }
    components.workspace.SettingRow ++> components.workspace.McpSection { SettingRow }
    models ++> components.workspace.McpSection { AccessTokenView }
    services.mcp.tokens ++> components.workspace.McpSection {
        ListAccessTokens,
        CreateAccessToken,
        RevokeAccessToken,
    }
    components.common.glyphs ++> components.workspace.McpTokenDialog { Spinner }
    components.ui.button ++> components.workspace.McpTokenDialog { Button }
    components.ui.dialog ++> components.workspace.McpTokenDialog {
        Dialog,
        DialogContent,
        DialogHeader,
        DialogTitle,
        DialogDescription,
        DialogFooter,
    }
    components.ui.input ++> components.workspace.McpTokenDialog { Input }
    components.ui.label ++> components.workspace.McpTokenDialog { Label }
    components.workspace.McpTokenMade ++> components.workspace.McpTokenDialog {
        McpTokenMade,
    }
    lib.run ++> components.workspace.McpTokenDialog { launch }
    components.ui.label ++> components.workspace.McpTokenMade { Label }
    components.workspace.CopyLine ++> components.workspace.McpTokenMade { CopyLine }
    components.ui.badge ++> components.workspace.McpTokenRow { Badge }
    components.ui.button ++> components.workspace.McpTokenRow { Button }
    lib.dates ++> components.workspace.McpTokenRow { prettyDay }
    models ++> components.workspace.McpTokenRow { AccessTokenView }
    components.common.glyphs ++> components.workspace.OrganizationSection { Spinner }
    components.ui.button ++> components.workspace.OrganizationSection { Button }
    components.ui.input ++> components.workspace.OrganizationSection { Input }
    components.ui.skeleton ++> components.workspace.OrganizationSection { Skeleton }
    components.workspace.SectionPanel ++> components.workspace.OrganizationSection {
        SectionPanel,
    }
    components.workspace.SettingRow ++> components.workspace.OrganizationSection {
        SettingRow,
    }
    lib.run ++> components.workspace.OrganizationSection { launch }
    lib.session ++> components.workspace.OrganizationSection {
        fetchProfile,
        patchProfile,
        cachedOrgName,
    }
    components.workspace.SectionPanel ++> components.workspace.PreferencesSection {
        SectionPanel,
    }
    components.workspace.SettingRow ++> components.workspace.PreferencesSection {
        SettingRow,
    }
    lib.theme ++> components.workspace.PreferencesSection { getThemePref, setThemePref }
    components.common.Reveal ++> components.workspace.ProjectsSection { Reveal }
    components.projects.ProjectTable ++> components.workspace.ProjectsSection {
        ProjectTable,
    }
    components.workspace.AddRow ++> components.workspace.ProjectsSection { AddRow }
    components.workspace.SectionPanel ++> components.workspace.ProjectsSection {
        SectionPanel,
    }
    lib.settings ++> components.workspace.ProjectsSection { openSettings }
    models ++> components.workspace.ProjectsSection { Project, RepoView }
    components.common.StepName ++> components.workspace.RoleRow { StepName }
    components.common.AiMark ++> components.workspace.RoleRow { AiMark }
    models ++> components.workspace.RoleRow { RoleView, StepView }
    components.ui.skeleton ++> components.workspace.RolesFrame { Skeleton }
    components.workspace.RoleRow ++> components.workspace.RolesFrame { ROLE_GRID }
    components.common.Reveal ++> components.workspace.RolesSection { Reveal }
    components.workspace.RoleRow ++> components.workspace.RolesSection { RoleRow }
    components.workspace.RolesFrame ++> components.workspace.RolesSection {
        RolesFrame,
        RolesHeads,
    }
    components.workspace.SectionPanel ++> components.workspace.RolesSection {
        SectionPanel,
    }
    models ++> components.workspace.RolesSection { RoleView, StepView }
    components.common.SetByFlowline ++> components.workspace.RolesSection {
        SetByFlowline,
    }
    components.ui.button ++> components.workspace.RowActions { Button }
    components.ui.dropdown_menu ++> components.workspace.RowActions {
        DropdownMenu,
        DropdownMenuTrigger,
        DropdownMenuContent,
        DropdownMenuItem,
        DropdownMenuSeparator,
    }
    components.workspace.icons ++> components.workspace.RowActions { IconMore }
    components.workspace.SectionHeader ++> components.workspace.SectionPanel {
        SectionHeader,
    }
    lib.dates ++> lib.facets { daysUntil, dueTone }
    models ++> lib.facets { TaskRow }
    constants ++> lib.filters { BOARD_FILTERS }
    lib.session ++> lib.filters { BOARD_FILTERS_KEY }
    models ++> lib.filters { Project }
    constants ++> lib.runs { ACP_AGENTS, RUN_LIMITS }
    models ++> lib.runs { AgentRunView, AskOption, RunAsk, RunEventView, RunEventPage }
    services.agents.agents ++> lib.runs { AnswerPermission, RetryRun, CancelRun }
    constants ++> lib.agents {
        ACP_AGENTS,
        AGENT_SETUP,
        AI_PROVIDERS,
        COMMAND_JOINED,
        COMMAND_JOINS,
    }
    lib.runs ++> lib.agents { asksFirst, codingAgent }
    services.agents.crew ++> lib.agents { ListAgents, SaveAgent }
    models ++> lib.agents { AgentView, AiKeys, ProviderView, StepView }
    services.agents.events ++> lib.runs { ListRunEvents }
    lib.runs ++> lib.chat { RunMoment, timeline }
    lib.workspace ++> lib.chat { recountProjects }
    models ++> lib.chat { ChatAsk, ChatView, ChatLine, ChatPage, RunEventView }
    services.agents.chat ++> lib.chat {
        StartChat,
        SendChat,
        StopChat,
        ListChats,
        ListChatEvents,
    }
    lib.auth ++> lib.session { jacIsLoggedIn, jacLogout, signedInName }
    lib.chat ++> lib.session { CHAT_KEY }
    lib.project ++> lib.session { PROJECT_KEY }
    lib.run ++> lib.session { shared, Kept }
    lib.workspace ++> lib.session { forgetWorkspace }
    models ++> lib.session { OrganizationView }
    services.workspace.workspace ++> lib.session { GetOrganization, SaveOrganization }
    lib.failure ++> lib.workspace { failureOf }
    lib.run ++> lib.workspace { shared, Kept, launch }
    services.projects.projects ++> lib.workspace { ListProjects }
    services.workspace.workspace ++> lib.workspace { GetWorkspace }
    constants ++> models { is_pr_link, AI_PROVIDERS }
    components.agents.AgentsPanel ++> pages.ai { AgentsPanel }
    components.chat.ChatButton ++> pages.ai { ChatButton }
    components.agents.AiTabs ++> pages.ai { AiTabs, AI_TABS }
    components.ai.AiState ++> pages.ai { AiState }
    components.ai.CameOnNote ++> pages.ai { CameOnNote }
    components.ai.StartCard ++> pages.ai { StartCard }
    constants ++> pages.ai { ACP_AGENTS }
    lib.agents ++> pages.ai { agentsState, agentsWords, keyOf, makerOf, modelOfAll }
    lib.runs ++> pages.ai { codingAgent }
    lib.dates ++> pages.ai { todayIso }
    services.agents.crew ++> pages.ai { ListAgents, UseAgent }
    components.agents.ChooseAgent ++> pages.ai { ChooseAgent }
    components.agents.ChooseForm ++> pages.ai { ChooseForm }
    components.ai.RunList ++> pages.ai { RunList }
    components.common.LoadFailed ++> pages.ai { LoadFailed }
    lib.failure ++> pages.ai { failureOf }
    lib.run ++> pages.ai { together, launch }
    lib.session ++> pages.ai { AI_SHAPE_KEY }
    lib.workspace ++> pages.ai { cachedView, forgetWorkspace, loadWorkspace }
    models ++> pages.ai { AgentRunLine, AgentRunPage, AgentView, AiKeys, AiSettings }
    services.agents.agents ++> pages.ai {
        PauseAgents,
        GetAiSettings,
        SeenAlwaysOn,
        ListAgentRuns,
        RetryRun,
        CancelRun,
    }
    services.agents.keys ++> pages.ai { ListAiKeys, StartAgents, TestProvider }
    components.board.BoardActions ++> pages.board { BoardActions }
    components.board.BoardSkeleton ++> pages.board { BoardSkeleton, rememberGroups }
    components.board.ColumnHeads ++> pages.board { ColumnHeads }
    components.board.DisplayMenu ++> pages.board { loadHideEmpty, keepHideEmpty }
    components.board.FilterBar ++> pages.board { FilterBar }
    components.board.FilteredEmpty ++> pages.board { FilteredEmpty }
    components.board.FirstTask ++> pages.board { FirstTask }
    components.board.MoveDialog ++> pages.board { MoveDialog }
    components.board.NewTaskDialog ++> pages.board { NewTaskDialog }
    components.board.NoFlowLine ++> pages.board { NoFlowLine }
    components.board.OlderDone ++> pages.board { OlderDone }
    components.board.StepGroup ++> pages.board { StepGroup }
    components.board.TaskCells ++> pages.board { githubColumn, aiColumn, roleOf }
    components.board.TaskDialog ++> pages.board { TaskDialog }
    components.common.FilterSets ++> pages.board { FilterSetMenu }
    components.common.LineBar ++> pages.board { LineBar }
    components.common.LoadFailed ++> pages.board { LoadFailed, StaleDataStrip }
    components.common.ProjectHead ++> pages.board { ProjectHead }
    components.common.Reveal ++> pages.board { Reveal }
    components.flowlines.kinds ++> pages.board { moveRefusal }
    constants ++> pages.board { STATUSES, STATUS_KIND, KIND_STATUS, KIND_COLORS }
    lib.auth ++> pages.board { jacIsLoggedIn }
    lib.dates ++> pages.board { todayIso, dueTone }
    lib.facets ++> pages.board { readQuery, rowHas, typedHit }
    lib.failure ++> pages.board { failureOf }
    lib.filters ++> pages.board {
        defaultProject,
        filterKey,
        filterValue,
        trimFilters,
        readBoardFilters,
        keepBoardFilters,
    }
    lib.motion ++> pages.board { travel, flyTitle }
    lib.project ++> pages.board { currentProject, pickProject }
    lib.run ++> pages.board { launch, together }
    lib.utils ++> pages.board { fmtEstimate, parseEstimate }
    lib.workspace ++> pages.board {
        rememberWorkspace,
        forgetWorkspace,
        cachedProjects,
        recountProjects,
    }
    models ++> pages.board {
        Project,
        TaskRow,
        TaskView,
        StepView,
        RepoView,
        RoleView,
        FilterSetView,
        TaskPage,
    }
    services.board.board ++> pages.board { BoardSnapshot }
    services.filters.filters ++> pages.board { SetBoardFilters }
    services.github.events ++> pages.board { DrainGithubEvents }
    services.github.github ++> pages.board { SyncGithub, CreateIssueFromTask }
    services.tasks.tasks ++> pages.board {
        ListTasks,
        GetTask,
        CreateTask,
        UpdateTask,
        MoveTask,
        SetMoveInfo,
        DeleteTask,
    }
    components.board.TaskDialog ++> pages.flowlines { TaskDialog }
    components.flowlines.EmptyFlowLine ++> pages.flowlines { EmptyFlowLine }
    components.common.LoadFailed ++> pages.flowlines { LoadFailed }
    components.common.ProjectHead ++> pages.flowlines { ProjectHead }
    components.common.Reveal ++> pages.flowlines { Reveal }
    components.flowlines.FlowCanvas ++> pages.flowlines { FlowCanvas }
    components.flowlines.FlowKey ++> pages.flowlines { FlowKey }
    components.flowlines.FlowSkeleton ++> pages.flowlines { FlowSkeleton }
    components.flowlines.FlowFacts ++> pages.flowlines { FlowFacts }
    components.flowlines.FlowLine ++> pages.flowlines { FlowLine }
    components.flowlines.FlowToolbar ++> pages.flowlines { FlowToolbar }
    components.flowlines.StepList ++> pages.flowlines { StepList }
    components.flowlines.StepTasksPanel ++> pages.flowlines { StepTasksPanel }
    components.flowlines.geometry ++> pages.flowlines { clampZoom, nextStop, detailOf }
    components.flowlines.kinds ++> pages.flowlines { moveRefusal }
    components.flowlines.lanes ++> pages.flowlines {
        laneLayout,
        laneRects,
        laneFitCap,
        LANE_ZOOM_CAP,
        LANE_ZOOM_MIN,
        LANE_LABEL_W,
        LANE_LABEL_NARROW,
    }
    components.ui.sheet ++> pages.flowlines {
        Sheet,
        SheetContent,
        SheetTitle,
        SheetDescription,
    }
    constants ++> pages.flowlines { KIND_STATUS }
    lib.failure ++> pages.flowlines { failureOf }
    lib.filters ++> pages.flowlines { defaultProject }
    lib.project ++> pages.flowlines { currentProject, pickProject }
    lib.run ++> pages.flowlines { together, launch }
    lib.utils ++> pages.flowlines { fmtEstimate, parseEstimate }
    lib.workspace ++> pages.flowlines {
        loadWorkspace,
        forgetWorkspace,
        cachedProjects,
        recountProjects,
    }
    models ++> pages.flowlines {
        Project,
        StepView,
        TaskRow,
        TaskView,
        RoleView,
        TaskPage,
    }
    services.flowlines.flowlines ++> pages.flowlines {
        GetFlowLine,
        ListStepTasks,
        SeedWorkspace,
    }
    services.tasks.tasks ++> pages.flowlines { UpdateTask, DeleteTask }
    pages.workspace ++> pages.github { page as WorkspacePage }
    components.landing.Faq ++> pages.index { Faq }
    components.landing.HowItWorks ++> pages.index { HowItWorks }
    components.landing.FeatureCards ++> pages.index { FeatureCards }
    components.landing.Hero ++> pages.index { Hero }
    components.landing.SiteFooter ++> pages.index { SiteFooter }
    components.landing.SiteNav ++> pages.index { SiteNav }
    lib.auth ++> pages.index { jacIsLoggedIn }
    lib.session ++> pages.index { checkSession }
    components.chat.ChatDock ++> pages.layout { ChatDock }
    lib.chat ++> pages.layout { tellChatShown }
    lib.setup ++> pages.layout { backToSetup }
    components.chrome.ChromeEvents ++> pages.layout { ChromeEvents }
    components.chrome.KeyboardSheet ++> pages.layout { KeyboardSheet }
    components.chrome.PhoneHeader ++> pages.layout { PhoneHeader }
    components.chrome.SetupBar ++> pages.layout { SetupBar }
    components.chrome.Shortcuts ++> pages.layout { Shortcuts }
    components.chrome.Sidebar ++> pages.layout { Sidebar }
    components.chrome.SidebarLink ++> pages.layout { isCurrent }
    components.chrome.TabBar ++> pages.layout { TabBar }
    components.chrome.Toasts ++> pages.layout { Toasts }
    components.common.CommandPalette ++> pages.layout { CommandPalette, NAV_PAGES }
    lib.auth ++> pages.layout { jacIsLoggedIn }
    lib.keys ++> pages.layout { modKey }
    lib.run ++> pages.layout { launch }
    lib.settings ++> pages.layout {
        MOVED_TABS,
        SETTINGS_PATHS,
        askedSettings,
        onSettingsAddress,
        sectionNamed,
        settingsLink,
    }
    components.settings.SettingsWindow ++> pages.layout { SettingsWindow }
    components.projects.NewProject ++> pages.layout { NewProject }
    lib.project ++> pages.layout { pickProject }
    lib.session ++> pages.layout {
        cachedOrgName,
        cachedAccount,
        rememberOrgName,
        rememberAccount,
        fetchMe,
        signOut,
    }
    lib.theme ++> pages.layout { getThemePref, applyTheme, watchTheme, setThemePref }
    components.auth.AuthBand ++> pages.login { AuthBand }
    components.auth.AuthGlyphs ++> pages.login { ClockGlyph }
    components.auth.PasswordField ++> pages.login { PasswordField }
    components.auth.SsoButtons ++> pages.login { SsoButtons }
    components.common.glyphs ++> pages.login { Spinner, WarnIcon }
    components.landing.Wordmark ++> pages.login { Wordmark }
    components.ui.button ++> pages.login { Button }
    components.ui.input ++> pages.login { Input }
    components.ui.label ++> pages.login { Label }
    lib.auth ++> pages.login { jacIsLoggedIn, jacLogin, jacSignup }
    lib.session ++> pages.login {
        forgetSession,
        checkSession,
        rememberAccount,
        LIVE_KEY,
        SIGNED_OUT_KEY,
    }
    lib.signup ++> pages.login { signupProblem }
    components.common.LoadFailed ++> pages.overview { LoadFailed }
    lib.settings ++> pages.overview { NEW_PROJECT_LINK }
    components.common.Reveal ++> pages.overview { Reveal }
    components.dashboard.FirstRun ++> pages.overview { FirstRun }
    components.dashboard.Headline ++> pages.overview { Headline, headlineParts }
    components.dashboard.HistoryFilters ++> pages.overview { HistoryFilters }
    components.dashboard.NeedsYou ++> pages.overview { NeedsYou }
    components.dashboard.OverTime ++> pages.overview { OverTime }
    components.dashboard.OverviewFigures ++> pages.overview { OverviewFigures }
    components.dashboard.ProjectBars ++> pages.overview { ProjectBars }
    components.dashboard.ThroughputChart ++> pages.overview { ThroughputChart }
    components.dashboard.figureRows ++> pages.overview {
        figureRows,
        lateFigure,
        daysLate,
        firstWeek,
        FIRST_WEEK,
    }
    components.dashboard.needsRows ++> pages.overview {
        DAY_LABELS,
        relDay,
        plural,
        countAll,
        stepChip,
        workRow,
        dueRow,
        withBlocked,
        withReview,
        group,
    }
    components.ui.skeleton ++> pages.overview { Skeleton }
    constants ++> pages.overview { FLOW_LINE_TEMPLATES }
    lib.dates ++> pages.overview { todayIso, daysUntil, prettyDay }
    lib.failure ++> pages.overview { failureOf }
    lib.run ++> pages.overview { launch, shared, Kept }
    lib.session ++> pages.overview { fetchOrgName, cachedOrgName, OVERVIEW_SHAPE_KEY }
    lib.workspace ++> pages.overview { loadWorkspace }
    models ++> pages.overview {
        Project,
        StepView,
        TaskRow,
        TaskTotals,
        LogTotals,
        WeeklyHistory,
        TaskPage,
    }
    services.insights.insights ++> pages.overview {
        OverviewSnapshot,
        OverviewData,
        ReviewItem,
        AgingItem,
        BlockedItem,
    }
    services.tasks.tasks ++> pages.overview { TaskHistory, ListTasks }
    components.board.TaskDialog ++> pages.roadmap { TaskDialog }
    components.common.LineBar ++> pages.roadmap { LineBar }
    components.common.LoadFailed ++> pages.roadmap { LoadFailed }
    components.common.ProjectHead ++> pages.roadmap { ProjectHead }
    components.common.Reveal ++> pages.roadmap { Reveal }
    components.flowlines.kinds ++> pages.roadmap { colorKey, moveRefusal }
    components.roadmap.RoadmapAgenda ++> pages.roadmap { RoadmapAgenda }
    components.roadmap.RoadmapEmpty ++> pages.roadmap { RoadmapEmpty }
    components.roadmap.RoadmapNotes ++> pages.roadmap { RoadmapNotes }
    components.roadmap.RoadmapToolbar ++> pages.roadmap { RoadmapToolbar, WEEK_CHOICES }
    components.roadmap.Timeline ++> pages.roadmap { RoadmapTimeline }
    components.roadmap.span ++> pages.roadmap { shiftIso, mondayOf, weeksIn }
    constants ++> pages.roadmap { STATUSES, STATUS_KIND, KIND_STATUS, KIND_COLORS }
    lib.dates ++> pages.roadmap { todayIso, prettyDay, dueTone }
    lib.failure ++> pages.roadmap { failureOf }
    lib.filters ++> pages.roadmap { defaultProject }
    lib.project ++> pages.roadmap { currentProject }
    lib.utils ++> pages.roadmap { fmtEstimate, parseEstimate }
    lib.run ++> pages.roadmap { launch }
    lib.workspace ++> pages.roadmap { loadWorkspace, cachedProjects, recountProjects }
    models ++> pages.roadmap { Project, TaskRow, TaskView, StepView, RoleView }
    services.roadmap.roadmap ++> pages.roadmap { RoadmapSnapshot }
    services.tasks.tasks ++> pages.roadmap { UpdateTask, DeleteTask }
    components.common.LoadFailed ++> pages.setup { LoadFailed }
    components.setup.SetupCard ++> pages.setup { SetupCard }
    components.setup.WorkspaceStep ++> pages.setup { WorkspaceStep }
    components.setup.GithubStep ++> pages.setup { GithubStep }
    components.setup.AgentsStep ++> pages.setup { AgentsStep }
    components.setup.TestsStep ++> pages.setup { TestsStep }
    lib.setup ++> pages.setup { askedStep, showStep }
    components.ui.skeleton ++> pages.setup { Skeleton }
    constants ++> pages.setup { FLOW_LINE_TEMPLATES, SETUP_TEMPLATE }
    lib.failure ++> pages.setup { failureOf }
    lib.session ++> pages.setup { fetchProfile, patchProfile }
    lib.workspace ++> pages.setup { forgetWorkspace, loadWorkspace }
    models ++> pages.setup { StepView }
    services.flowlines.flowlines ++> pages.setup { GetFlowLine, SeedWorkspace }
    services.projects.projects ++> pages.setup { ListProjects, SaveProject }
    pages.overview ++> pages.workspace { page as OverviewPage }
    constants ++> services.agents.agents { AGENT_LIMITS }
    models ++> services.agents.agents {
        Task,
        AgentRuns,
        AgentRun,
        RunResult,
        RunAsk,
        AiSettings,
        AgentRunView,
        AgentRunLine,
        AgentRunPage,
        agent_run_view,
        agent_runs_box,
        agents_started,
        resolve,
        owned,
        settle_ai,
        projects_of,
        roles_of,
        Agent,
        Agents,
    }
    services.agents.runs ++> services.agents.agents { CODING }
    services.sharedindex ++> services.agents.agents { note_queued }
    services.util ++> services.agents.agents {
        now_iso,
        page_bounds,
        shift_day,
        today_iso,
    }
    constants ++> services.agents.crew {
        AGENT_TOOLS,
        AGENT_DUTIES,
        AGENT_SETUP,
        COMMAND_JOINED,
        COMMAND_JOINS,
        ACP_AGENTS,
        ROLE_AGENT_MODEL,
        ROLE_SKILLS,
    }
    models ++> services.agents.crew {
        Repo,
        Agent,
        Agents,
        AgentView,
        Role,
        WorkflowStep,
        AgentRun,
        AgentRuns,
        AiProviders,
        agent_implements,
        agents_box,
        ai_providers_box,
        roles_of,
        steps_of,
        week_start,
        resolve,
        owned,
        on_attached,
    }
    services.agents.keys ++> services.agents.crew {
        refusal,
        has_key,
        key_problem,
        keep_key,
    }
    services.util ++> services.agents.crew { now_iso, today_iso }
    services.agents.crew ++> services.flowlines.flowlines { role_agents }
    constants ++> services.agents.sandbox { RUN_LIMITS }
    services.github.util ++> services.agents.sandbox { GITHUB_WEB }
    models ++> services.agents.events {
        AgentRun,
        ChatSession,
        RunEvent,
        RunEventPage,
        events_of,
        run_event_view,
    }
    services.agents.agents ++> services.agents.events { find_run }
    services.util ++> services.agents.events { page_bounds, now_iso }
    constants ++> services.agents.events { RUN_LIMITS }
    models ++> services.agents.runapi {
        AgentRun,
        ChatSession,
        RunResult,
        RunAsk,
        AskOption,
        home_of,
    }
    services.agents.coding ++> services.agents.runapi {
        LEASE,
        ASK_SECONDS,
        RUN_SECONDS,
        TOKEN_SECONDS,
        EVENTS_CAP,
        stamp_after,
        fresh_token,
        passed_limit,
    }
    services.agents.events ++> services.agents.runapi {
        EVENT_TEXT,
        sent_text,
        good_events,
        store_events,
    }
    services.agents.agents ++> services.agents.runapi { settle_run_task }
    constants ++> services.agents.runapi { RUN_LIMITS }
    services.agents.runtokens ++> services.agents.runapi {
        read_run_token,
        open_run,
        open_chat,
    }
    services.mcp.server ++> services.agents.runapi { MAX_BODY_BYTES, bearer_of, reply }
    services.sharedindex ++> services.agents.runapi {
        workspace_root,
        stretch_run_tokens,
    }
    services.util ++> services.agents.runapi { minutes_since, now_iso }
    models ++> services.agents.runtokens { AgentRun, ChatSession, resolve, owned }
    services.mcp.tokens ++> services.agents.runtokens { token_digest }
    services.sharedindex ++> services.agents.runtokens {
        RunToken,
        run_tokens_box,
        find_run_token,
        void_run_tokens,
    }
    constants ++> services.agents.chat { RUN_LIMITS, ROLE_AGENT_MODEL }
    models ++> services.agents.chat {
        AgentRuns,
        ChatAsk,
        ChatPage,
        ChatSession,
        HasRepo,
        Project,
        Repo,
        RunEvent,
        RunResult,
        agent_runs_box,
        chat_line,
        chat_view,
        chats_of,
        events_of,
        owned,
        repo_of_project,
        resolve,
        run_event_view,
    }
    services.agents.coding ++> services.agents.chat {
        LEASE,
        TOKEN_SECONDS,
        UP_SINCE,
        WORKSPACES_AT_ONCE,
        EVENTS_CAP,
        runner_setup,
        server_room,
        stamp_after,
        token_ask,
    }
    services.agents.events ++> services.agents.chat { EVENTS_PAGE, EVENTS_PAGE_MAX }
    services.agents.runs ++> services.agents.chat { CHAT }
    services.agents.keys ++> services.agents.chat {
        refusal,
        tokens_left,
        note_tokens,
        has_key,
        key_trouble,
        note_refused,
    }
    services.agents.runtokens ++> services.agents.chat {
        CHAT_TOKEN_SCOPES,
        make_run_tokens,
    }
    services.agents.sandbox ++> services.agents.chat {
        own_address,
        sandbox_host,
        sandbox_name,
        start_sandbox,
        stop_sandbox,
    }
    services.github.util ++> services.agents.chat { GITHUB_WEB, repo_token }
    services.sharedindex ++> services.agents.chat {
        workspace_root,
        queued_workspaces,
        drop_queued,
        note_queued,
        note_served,
        void_run_tokens,
    }
    services.util ++> services.agents.chat { now_iso, minutes_since, page_bounds }
    constants ++> services.agents.keys { AI_PROVIDERS }
    models ++> services.agents.keys {
        AgentRuns,
        AiKeys,
        AiProvider,
        AiProviders,
        ProviderView,
        agent_runs_box,
        agents_started,
        ai_providers_box,
    }
    services.agents.sandbox ++> services.agents.keys { sandbox_host }
    services.util ++> services.agents.keys { now_iso, today_iso }
    constants ++> services.agents.runs { AGENT_LIMITS, RUN_LIMITS, RUN_NAMES }
    models ++> services.agents.runs {
        Agent,
        RunResult,
        runs_of_task,
        steps_of,
        on_its_own,
        GithubConnection,
        Project,
        Repo,
        resolve,
        owned,
        Task,
        WorkflowStep,
        AgentRun,
        agents_on_step,
        active_run,
        agent_runs_box,
        agent_run_key,
        agents_started,
        on_attached,
        repo_of_project,
        settle_ai,
        HasRepo,
    }
    services.agents.keys ++> services.agents.runs { key_trouble, tokens_left }
    services.agents.sandbox ++> services.agents.runs { sandbox_host }
    services.sharedindex ++> services.agents.runs { note_queued }
    constants ++> services.agents.coding { AGENT_LIMITS, RUN_LIMITS }
    models ++> services.agents.coding {
        on_its_own,
        Agent,
        AgentRun,
        ChatSession,
        GithubConnection,
        AgentRuns,
        RunResult,
        RunAsk,
        RunLimits,
        Task,
        WorkflowStep,
        agent_implements,
        agents_started,
        resolve,
        owned,
        settle_ai,
    }
    services.agents.crew ++> services.agents.coding { runner_problem, skill_of }
    services.agents.keys ++> services.agents.coding {
        provider_credentials,
        tokens_left,
        note_tokens,
        has_key,
        key_trouble,
        note_refused,
    }
    services.agents.metrics ++> services.agents.coding { note_run }
    services.agents.runs ++> services.agents.coding {
        CODING,
        CHAT,
        BRANCH_PREFIX,
        catalogue_name,
        edits_on,
        contents_short,
        open_pull_of,
        pull_branch,
    }
    services.agents.runs ++> services.tasks.tasks { queue_agents }
    services.agents.runtokens ++> services.agents.coding { make_run_tokens, OPEN_RUN }
    services.agents.sandbox ++> services.agents.coding {
        own_address,
        sandbox_host,
        sandbox_name,
        start_sandbox,
        stop_sandbox,
    }
    services.github.util ++> services.agents.keys { http_call }
    services.github.util ++> services.agents.coding {
        GITHUB_WEB,
        NO_CONTENTS,
        repo_token,
        bot_author,
        review_notes,
    }
    services.log.log ++> services.agents.coding { record_task_event }
    services.agents.pulls ++> services.agents.coding {
        files_changed,
        pull_news,
        forget_pull,
        pull_due,
        pull_ask,
        ask_pull,
        link_pull,
        PULL_TRIES,
    }
    models ++> services.agents.pulls {
        AgentRun,
        GithubConnection,
        RunPost,
        RunResult,
        Task,
        WorkflowStep,
        resolve,
        owned,
    }
    services.util ++> services.agents.pulls { ensure_arrows }
    constants ++> services.agents.verdicts { FLOW_LINE_TEMPLATES, SETUP_TEMPLATE }
    models ++> services.agents.verdicts {
        AgentRun,
        RunPost,
        Task,
        WorkflowStep,
        WorkflowSteps,
        resolve,
        owned,
        runs_of_task,
        on_its_own,
    }
    services.util ++> services.agents.verdicts { ensure_arrows, now_iso }
    services.agents.runtokens ++> services.agents.verdicts { open_run }
    services.tasks.tasks ++> services.agents.verdicts { land_on_step }
    services.log.log ++> services.agents.verdicts { record_task_event }
    services.agents.verdicts ++> services.agents.coding {
        finish_words,
        before_words,
        follow_verdict,
    }
    services.agents.outbox ++> services.agents.coding {
        due_posts,
        tend_posts,
        start_posts,
    }
    services.agents.outbox ++> services.agents.verdicts { plan_post }
    services.agents.outbox ++> services.agents.pulls { plan_post }
    models ++> services.agents.outbox {
        AgentRun,
        AgentRuns,
        GithubConnection,
        RunPost,
        Task,
        WorkflowStep,
        resolve,
        owned,
        on_its_own,
        valid_full_name,
    }
    services.github.util ++> services.agents.outbox {
        close_issue,
        installation_token,
        label_writes,
        put_label,
        post_comment,
        repo_policy,
        shift_label,
        write_failed,
    }
    services.log.log ++> services.agents.outbox { record_task_event }
    services.github.util ++> services.github.merge { gh_request }
    services.github.merge ++> services.agents.outbox { post_review, merge_step }
    services.agents.runs ++> services.agents.outbox { open_pull_of }
    services.agents.runs ++> services.agents.verdicts {
        open_pull_of,
        pushed_head,
        rounds_over,
        after_merge,
    }
    services.tasks.tasks ++> services.agents.outbox { land_on_step }
    services.util ++> services.agents.outbox { minutes_since, knob }
    constants ++> services.agents.outbox { RUN_LIMITS }
    services.agents.keys ++> services.agents.verdicts { saved_secrets }
    services.agents.verdicts ++> services.mcp.tools { give_verdict }
    services.agents.verdicts ++> services.projects.projects { ensure_verdicts }
    services.github.util ++> services.agents.pulls {
        open_pull,
        repo_policy,
        shift_label,
    }
    services.log.log ++> services.agents.pulls { record_task_event }
    services.tasks.tasks ++> services.agents.pulls { land_on_step }
    services.sharedindex ++> services.agents.coding {
        workspace_root,
        queued_workspaces,
        drop_queued,
        note_served,
        void_run_tokens,
    }
    services.util ++> services.agents.coding { minutes_since, knob }
    models ++> services.board.board {
        Project,
        Task,
        TaskRow,
        RepoView,
        RoleView,
        StepView,
        FilterSetView,
        FilterSets,
        GithubConnectionView,
        hydrate_rows,
        project_working,
        default_project,
        categories_of,
        resolve,
        owned,
    }
    services.util ++> services.board.board {
        page_bounds,
        done_cutoff,
        order_working,
        ensure_tallies,
        ensure_arrows,
    }
    services.workspace.workspace ++> services.board.board { workspace_view, GuideView }
    constants ++> services.filters.filters {
        FILTER_TABLES,
        FILTER_SET_PAGES,
        PRIORITIES,
    }
    models ++> services.filters.filters {
        FilterSet,
        FilterSets,
        filter_set_view,
        filter_sets_box,
        page_filter_sets,
        resolve,
        on_attached,
        owned,
    }
    services.util ++> services.filters.filters { now_iso }
    constants ++> services.flowlines.flowlines {
        STEP_KINDS,
        STATUS_KIND,
        CARRY_KINDS,
        TRANSITION_TRIGGERS,
        FLOW_LINE_TEMPLATES,
        SETUP_TEMPLATE,
    }
    models ++> services.flowlines.flowlines {
        WorkflowStep,
        WorkflowSteps,
        Task,
        Role,
        StepView,
        TaskPage,
        Project,
        hydrate_rows,
        step_view,
        resolve,
        on_attached,
        owned,
        home_of,
        default_project,
        project_working,
        steps_of,
        roles_box,
        steps_box,
        agents_on_step,
        agents_started,
    }
    services.util ++> services.flowlines.flowlines {
        now_iso,
        page_bounds,
        done_cutoff,
        ensure_tallies,
        ensure_arrows,
        role_named,
    }
    models ++> services.github.events { GithubConnection }
    services.github.github ++> services.github.events {
        DRAIN_LIMIT,
        connection_of,
        not_connected,
        drain_deliveries,
    }
    services.github.util ++> services.github.events { bot_login, contents_of }
    services.sharedindex ++> services.github.events {
        root_for_installation,
        enqueue_delivery,
        touch_installation,
    }
    services.util ++> services.github.events { now_iso }
    constants ++> services.github.github { STATUSES, MERGE_SUGGEST_STATUSES }
    models ++> services.github.github {
        Project,
        Repo,
        Task,
        TaskView,
        WorkflowStep,
        GithubConnection,
        GithubConnectionView,
        GhRepoRow,
        GhIssueRow,
        GhPrRow,
        HasRepo,
        resolve,
        on_attached,
        owned,
        repo_view,
        tasks_by_issue,
        tasks_by_pr,
        tasks_by_pr_link,
        unnumbered_pr_links,
        children_of,
        earliest_synced,
        status_peak,
        count_task,
        task_project,
        seeded_done,
        history_days,
        shift_history,
        steps_of,
    }
    services.github.util ++> services.github.github {
        MANUAL_OWNER,
        contents_of,
        missing_config,
        install_url,
        new_state,
        installation_token,
        forget_installation,
        valid_full_name,
        gh_request,
        exchange_code,
        user_owns_installation,
        clock,
        acquire_sync_lease,
        sync_step_labels,
        ensure_repo_labels,
        open_task_issue,
        log,
    }
    services.log.log ++> services.github.github { record_task_event, log_imports }
    services.sharedindex ++> services.github.github {
        bind_installation,
        unbind_installation,
        root_for_installation,
        installation_seen_at,
        pending_deliveries,
        mark_delivered,
        purge_deliveries,
        read_repo_list,
        store_repo_list,
    }
    services.tasks.tasks ++> services.github.github {
        find_task,
        status_for_step,
        follow_trigger,
    }
    services.agents.sandbox ++> services.github.github { sandbox_host }
    services.util ++> services.github.github {
        now_iso,
        minutes_since,
        clean_tags,
        shift_day,
        today_iso,
    }
    models ++> services.github.schedule { GithubConnection }
    services.github.github ++> services.github.schedule {
        SyncGithub,
        SYNC_LEASE_SECONDS,
        connection_of,
    }
    services.github.util ++> services.github.schedule {
        acquire_sync_lease,
        release_sync_lease,
        lease_owner,
        log,
    }
    services.sharedindex ++> services.github.schedule {
        due_installations,
        note_sync_at,
        release_binding,
        workspace_root,
    }
    services.util ++> services.github.schedule { minutes_since }
    models ++> services.github.util {
        valid_full_name,
        Task,
        Repo,
        GithubConnection,
        steps_of,
        Project,
        HasRepo,
        on_its_own,
    }
    services.log.log ++> services.github.util { record_task_event }
    services.sharedindex ++> services.github.util {
        acquire_lease,
        release_lease,
        lease_holder,
    }
    services.util ++> services.github.util { ensure_arrows }
    models ++> services.insights.insights {
        Project,
        Task,
        TaskRow,
        TaskTotals,
        LogTotals,
        TaskNames,
        task_names,
        rows_from,
        open_tasks,
        done_since,
        projects_of,
        blocked_lines,
    }
    services.log.log ++> services.insights.insights { log_totals }
    services.tasks.tasks ++> services.insights.insights {
        task_totals,
        week_of,
        needs_attention,
        order_attention,
    }
    services.util ++> services.insights.insights {
        now_iso,
        ensure_tallies,
        ensure_history,
    }
    models ++> services.log.log {
        Project,
        Task,
        LogDay,
        LogEntry,
        LogPage,
        LogTotals,
        Logs,
        on_attached,
        logs_box,
        days_between,
        day_entries,
        day_task_entries,
        day_import_lines,
        task_entries_between,
        entry_key,
        note_entry,
    }
    services.util ++> services.log.log { today_iso, shift_day, page_bounds }
    models ++> services.mcp.server { ChatSession }
    services.agents.runtokens ++> services.mcp.server {
        read_run_token,
        open_run,
        open_chat,
    }
    services.mcp.tokens ++> services.mcp.server { read_token, touch_token }
    services.mcp.tools ++> services.mcp.server { listed_tools, call_tool, find_tool }
    services.sharedindex ++> services.mcp.server { AccessToken, workspace_root }
    models ++> services.mcp.tokens { AccessTokenView }
    services.agents.keys ++> services.mcp.tokens { refusal }
    services.sharedindex ++> services.mcp.tokens {
        AccessToken,
        access_tokens_box,
        find_access_token,
        access_tokens_of,
    }
    services.util ++> services.mcp.tokens { now_iso, minutes_since }
    constants ++> services.mcp.server { APP_VERSION }
    constants ++> services.mcp.tools { PRIORITIES, STATUS_KIND, BAD_PR, is_pr_link }
    models ++> services.mcp.tools {
        Project,
        WorkflowStep,
        TaskRow,
        TaskView,
        StepView,
        resolve,
        owned,
        default_project,
        steps_of,
    }
    services.board.board ++> services.mcp.tools { BoardSnapshot }
    services.flowlines.flowlines ++> services.mcp.tools { GetFlowLine }
    services.tasks.tasks ++> services.mcp.tools {
        ListTasks,
        GetTask,
        CreateTask,
        UpdateTask,
        MoveTask,
        AddChecklistItem,
        SetChecklistItem,
        CHECKLIST_MAX,
        CHECKLIST_TEXT_MAX,
    }
    services.util ++> services.mcp.tools { iso_day }
    services.workspace.workspace ++> services.mcp.tools {
        GetWorkspace,
        organization_of,
    }
    models ++> services.projects.projects {
        HasRepo,
        Project,
        Projects,
        Repo,
        resolve,
        on_attached,
        owned,
        projects_box,
    }
    services.util ++> services.projects.projects { now_iso }
    models ++> services.roadmap.roadmap {
        Project,
        Task,
        TaskRow,
        WorkflowStep,
        hydrate_rows,
        resolve,
        owned,
        project_open,
        project_done_since,
        done_in_window,
        steps_of,
        week_start,
    }
    services.flowlines.flowlines ++> services.roadmap.roadmap { landing_step }
    services.util ++> services.roadmap.roadmap {
        today_iso,
        shift_day,
        iso_day,
        ensure_tallies,
        done_cutoff,
    }
    models ++> services.roster.roster {
        Project,
        Repo,
        Role,
        Roles,
        RepoView,
        RoleView,
        HasRepo,
        repo_view,
        role_view,
        resolve,
        on_attached,
        owned,
        valid_full_name,
    }
    services.sharedindex ++> services.roster.roster { drop_repo_lists }
    constants ++> services.tasks.history { STATUSES, STATUS_KIND }
    models ++> services.tasks.history {
        Project,
        Projects,
        Task,
        WorkflowStep,
        steps_of,
    }
    constants ++> services.tasks.tasks {
        STATUSES,
        STATUS_KIND,
        KIND_STATUS,
        ACTIVE_STATUSES,
        is_pr_link,
    }
    models ++> services.tasks.tasks {
        Project,
        Projects,
        Task,
        TaskView,
        TaskPage,
        TaskTotals,
        WeeklyHistory,
        ProjectTally,
        WorkflowStep,
        hydrate_rows,
        resolve,
        on_attached,
        owned,
        home_of,
        all_tasks,
        all_tasks_in,
        open_tasks,
        done_tasks,
        done_tasks_in,
        done_since,
        done_before,
        done_before_in,
        working_tasks,
        project_tasks_in,
        project_open,
        project_done,
        project_done_in,
        project_done_before,
        project_done_before_in,
        done_since_count,
        project_done_since_count,
        project_working,
        step_column_peak,
        step_column_below,
        step_column_above,
        step_column,
        status_column_peak,
        status_column_below,
        status_column_above,
        status_column,
        task_project,
        count_task,
        tally_totals,
        categories_of,
        note_category,
        forget_category,
        projects_of,
        steps_of,
        rehome_task,
        week_start,
        CheckItem,
    }
    services.github.util ++> services.tasks.tasks {
        sync_issue_state,
        sync_step_labels,
        open_new_task_issue,
    }
    services.log.log ++> services.tasks.tasks { record_task_event, sync_task_links }
    services.tasks.history ++> services.tasks.tasks {
        HistoryBase,
        Column,
        QPred,
        SORT_FIELDS,
        board_columns,
        sorted_window,
        column_window,
        parts_count,
    }
    services.util ++> services.tasks.tasks {
        now_iso,
        today_iso,
        shift_day,
        page_bounds,
        clean_tags,
        short_id,
        iso_day,
        done_cutoff,
        order_working,
        done_day,
        moved_to_done,
        ensure_tallies,
        ensure_history,
        ensure_keys,
        ensure_arrows,
    }
    models ++> services.util {
        Task,
        WorkflowSteps,
        WorkflowStep,
        Role,
        projects_of,
        seeded_done,
        note_category,
        history_days,
        week_start,
    }
    models ++> services.workspace.workspace {
        Agents,
        Agent,
        AgentRuns,
        AgentRun,
        Project,
        Repo,
        WorkflowSteps,
        RepoView,
        RoleView,
        StepView,
        FilterSetView,
        GithubConnectionView,
        filter_set_view,
        filter_sets_of,
        repo_view,
        role_view,
        step_view,
        open_run_count,
        agents_started,
        agents_on_step,
        projects_of,
        roles_of,
        steps_of,
        Organization,
        OrganizationView,
    }
    services.github.github ++> services.workspace.workspace {
        connection_of,
        connection_view,
        ensure_bound,
        LIVE_WINDOW_MINUTES,
    }
    services.util ++> services.workspace.workspace {
        minutes_since,
        ensure_tallies,
        ensure_arrows,
    }
    services.agents.keys ++> services.workspace.workspace { has_key }
    services.agents.sandbox ++> services.workspace.workspace { sandbox_host }
    constants ++> services.workspace.workspace { ROLE_AGENT_MODEL }
    components.landing.shotData ++> components.landing.BoardShot {
        ShotRow,
        SHOT_STEPS,
        SHOT_ROWS,
    }
    components.common.AiMark ++> components.landing.BoardShot { AiMark }
    components.common.StepBadge ++> components.landing.BoardShot { StepIcon }
    components.common.StepBadge ++> components.board.StepHeadName { StepIcon }
    lib.chat ++> components.chat.ChatButton { chatShown, CHAT_STATE_EVENT, flipChat }
    components.common.AiMark ++> components.chat.ChatButton { AiMark }
    lib.keys ++> components.chat.ChatButton { keyHint, modKey }
    lib.settings ++> components.chrome.TabBar { openSettings }
    lib.settings ++> components.chrome.SidebarProjects { openSettings }
    lib.settings ++> components.common.CommandPalette {
        SETTINGS_SECTIONS,
        openSettings,
    }
    lib.settings ++> components.workspace.GithubSection { onSettingsAddress }
    components.common.CommandPalette ++> components.settings.SettingsWindow { PageIcon }
    components.settings.SettingsNav ++> components.settings.SettingsWindow {
        SettingsNav,
    }
    components.settings.SettingsPane ++> components.settings.SettingsWindow {
        SettingsPane,
    }
    components.ui.dialog ++> components.settings.SettingsWindow {
        Dialog,
        DialogContent,
        DialogTitle,
    }
    lib.run ++> components.settings.SettingsWindow { launch }
    components.chrome.SidebarLink ++> components.settings.SettingsNav {
        ITEM,
        ITEM_ON,
        ITEM_OFF,
    }
    components.common.CommandPalette ++> components.settings.SettingsNav { PageIcon }
    components.settings.MoreTop ++> components.settings.SettingsNav { MoreTop }
    components.common.AiMark ++> components.settings.MoreTop { AiMark }
    components.common.CommandPalette ++> components.settings.MoreTop { PageIcon }
    constants ++> components.settings.MoreTop { DOCS_URL }
    lib.workspace ++> components.settings.MoreTop { cachedAiOpen }
    lib.settings ++> components.settings.SettingsNav {
        SETTINGS_GROUPS,
        SETTINGS_SECTIONS,
    }
    lib.workspace ++> components.settings.SettingsNav { cachedProjects }
    components.settings.AccountSection ++> components.settings.SettingsPane {
        AccountSection,
    }
    components.workspace.GithubSection ++> components.settings.SettingsPane {
        GithubSection,
    }
    components.workspace.McpSection ++> components.settings.SettingsPane { McpSection }
    components.workspace.OrganizationSection ++> components.settings.SettingsPane {
        OrganizationSection,
    }
    components.workspace.PreferencesSection ++> components.settings.SettingsPane {
        PreferencesSection,
    }
    components.workspace.ProjectsSection ++> components.settings.SettingsPane {
        ProjectsSection,
    }
    components.workspace.RolesSection ++> components.settings.SettingsPane {
        RolesSection,
    }
    lib.workspace ++> components.settings.SettingsPane { loadWorkspace }
    models ++> components.settings.SettingsPane {
        Project,
        RoleView,
        RepoView,
        StepView,
    }
    components.agents.KeyField ++> components.settings.AiKeyRow { KeyField }
    lib.agents ++> components.settings.AiKeyRow {
        CHAT_AGENT,
        countWord,
        keyTerms,
        makerOf,
    }
    constants ++> components.settings.AiKeyRow { ACP_AGENTS }
    components.ui.button ++> components.settings.AiKeyRow { Button }
    components.workspace.SettingRow ++> components.settings.AiKeyRow { SettingRow }
    lib.run ++> components.settings.AiKeyRow { launch }
    models ++> components.settings.AiKeyRow { ProviderView }
    services.agents.keys ++> components.settings.AiKeyRow {
        StartAgents,
        SaveProviderKey,
        RemoveProviderKey,
        TestProvider,
    }
    components.ui.input ++> components.settings.AiLimitRow { Input }
    components.workspace.SettingRow ++> components.settings.AiLimitRow { SettingRow }
    lib.run ++> components.settings.AiLimitRow { launch }
    services.agents.keys ++> components.settings.AiLimitRow { SaveAiLimits }
    components.ai.WhatIsSent ++> components.settings.AiSentRow { WhatIsSent }
    components.common.CommandPalette ++> components.settings.AiSentRow { PageIcon }
    components.common.CommandPalette ++> components.settings.AccountSection { PageIcon }
    components.ui.button ++> components.settings.AccountSection { Button }
    components.workspace.SectionPanel ++> components.settings.AccountSection {
        SectionPanel,
    }
    components.workspace.SettingRow ++> components.settings.AccountSection {
        SettingRow,
    }
    lib.run ++> components.settings.AccountSection { launch }
    constants ++> services.agents.lineup { ACP_AGENTS, AI_PROVIDERS }
    models ++> services.agents.lineup { Agent, Agents }
    services.util ++> services.agents.lineup { now_iso }
    services.agents.lineup ++> services.agents.crew {
        acp_agent,
        agents_for_roles,
        provider_info,
        run_on,
    }
    services.agents.lineup ++> services.agents.keys {
        acp_agent,
        agents_for_roles,
        main_runner,
        provider_info,
        run_on,
    }
    services.agents.lineup ++> services.agents.coding { acp_agent, model_base }
    services.agents.lineup ++> services.agents.sandbox { acp_agent, model_base }
    services.agents.lineup ++> services.agents.agents { main_runner }
    models ++> lib.ready { AiKeys }
    lib.agents ++> lib.ready { keyOf, makerOf }
    lib.settings ++> lib.ready { openSettings }
    models ++> lib.repos { GhRepoRow }
    lib.setup ++> lib.repos { listRepos }
    lib.workspace ++> lib.repos { forgetWorkspace }
    services.github.github ++> lib.repos {
        SetRepoAutoSync,
        SetRepoAutoDone,
        SetRepoAutoClose,
        SetRepoLabelSync,
        SetRepoAutoIssue,
    }
    services.projects.projects ++> lib.repos { SetMainRepo }
    services.roster.roster ++> lib.repos { RemoveRepo }
    components.common.Tick ++> components.chrome.GuideRow { Tick }
    components.common.SettingsGroup ++> components.ai.ReadyList { SettingsGroup }
    components.common.Tick ++> components.ai.ReadyList { Tick }
    components.ui.button ++> components.ai.ReadyList { Button }
    lib.ready ++> components.ai.ReadyList { ReadyItem }
    lib.run ++> components.ai.ReadyList { launch }
    components.ai.ReadyList ++> components.ai.AgentSettings { ReadyList }
    components.common.SettingsGroup ++> components.ai.AgentSettings { SettingsGroup }
    components.common.glyphs ++> components.ai.AgentSettings { WarnIcon }
    components.settings.AiKeyRow ++> components.ai.AgentSettings { AiKeyRow }
    components.settings.AiLimitRow ++> components.ai.AgentSettings { AiLimitRow }
    components.settings.AiSentRow ++> components.ai.AgentSettings { AiSentRow }
    components.ui.button ++> components.ai.AgentSettings { Button }
    components.workspace.SettingRow ++> components.ai.AgentSettings { SettingRow }
    lib.agents ++> components.ai.AgentSettings { makerOf, modelOfAll, whoRuns }
    lib.ready ++> components.ai.AgentSettings { ReadyItem }
    lib.runs ++> components.ai.AgentSettings { codingAgent }
    models ++> components.ai.AgentSettings { AiKeys, AgentView }
    components.ai.AgentSettings ++> pages.ai { AgentSettings }
    components.ui.button ++> pages.ai { Button }
    lib.ready ++> pages.ai { AGENT_KEY_EVENT, readyItems, openReady }
    lib.ready ++> components.chat.ChatDock { openAgentKey }
    components.github.AutomationRow ++> components.projects.RepoSwitches {
        AutomationRow,
    }
    components.common.SettingsGroup ++> components.projects.RepoSwitches {
        SettingsGroup,
    }
    lib.repos ++> components.projects.RepoSwitches { flipRepo }
    lib.run ++> components.projects.RepoSwitches { launch }
    models ++> components.projects.RepoSwitches { RepoView }
    components.common.SettingsGroup ++> components.projects.ProjectRepoGroup {
        SettingsGroup,
    }
    components.github.RepoPicker ++> components.projects.ProjectRepoGroup { RepoPicker }
    components.projects.ProjectRepos ++> components.projects.ProjectRepoGroup {
        ProjectRepos,
    }
    components.workspace.AddRow ++> components.projects.ProjectRepoGroup { AddRow }
    lib.repos ++> components.projects.ProjectRepoGroup {
        makeMainRepo,
        removeRepo,
        pickableRepos,
    }
    lib.run ++> components.projects.ProjectRepoGroup { launch }
    lib.settings ++> components.projects.ProjectRepoGroup { openSettings }
    lib.setup ++> components.projects.ProjectRepoGroup { linkRepo }
    models ++> components.projects.ProjectRepoGroup { Project, RepoView, GhRepoRow }
    components.ui.button ++> components.projects.ProjectArchive { Button }
    components.workspace.ConfirmDialog ++> components.projects.ProjectArchive {
        ConfirmDialog,
    }
    components.workspace.SettingRow ++> components.projects.ProjectArchive {
        SettingRow,
    }
    lib.workspace ++> components.projects.ProjectArchive { forgetWorkspace }
    models ++> components.projects.ProjectArchive { Project, RepoView }
    services.projects.projects ++> components.projects.ProjectArchive { ArchiveProject }
    components.common.SettingsGroup ++> components.projects.ProjectBasics {
        SettingsGroup,
    }
    components.projects.ProjectArchive ++> components.projects.ProjectBasics {
        ProjectArchive,
    }
    components.projects.ProjectDialog ++> components.projects.ProjectBasics {
        ProjectDialog,
    }
    components.ui.button ++> components.projects.ProjectBasics { Button }
    components.workspace.SettingRow ++> components.projects.ProjectBasics { SettingRow }
    lib.workspace ++> components.projects.ProjectBasics { forgetWorkspace }
    models ++> components.projects.ProjectBasics { Project, RepoView }
    services.projects.projects ++> components.projects.ProjectBasics { SaveProject }
    components.ai.ReadyList ++> components.projects.ProjectSettings { ReadyList }
    components.common.SettingsGroup ++> components.projects.ProjectSettings {
        SettingsGroup,
    }
    components.projects.OnItsOwn ++> components.projects.ProjectSettings { OnItsOwn }
    components.projects.ProjectBasics ++> components.projects.ProjectSettings {
        ProjectBasics,
    }
    components.projects.ProjectRepoGroup ++> components.projects.ProjectSettings {
        ProjectRepoGroup,
    }
    components.projects.RepoSwitches ++> components.projects.ProjectSettings {
        RepoSwitches,
    }
    lib.ready ++> components.projects.ProjectSettings { ReadyItem }
    models ++> components.projects.ProjectSettings { Project, RepoView }
    components.common.LoadFailed ++> pages.project { LoadFailed }
    components.common.ProjectHead ++> pages.project { ProjectHead }
    components.projects.ProjectSettings ++> pages.project { ProjectSettings }
    constants ++> pages.project { ACP_AGENTS }
    lib.filters ++> pages.project { defaultProject }
    lib.project ++> pages.project { currentProject, pickProject }
    lib.ready ++> pages.project { readyItems, openReady }
    lib.run ++> pages.project { together }
    lib.workspace ++> pages.project { cachedView, loadWorkspace, forgetWorkspace }
    models ++> pages.project { AiKeys, AiSettings }
    services.agents.agents ++> pages.project { GetAiSettings }
    services.agents.keys ++> pages.project { ListAiKeys }
    components.common.CommandPalette ++> components.projects.ProjectTable { PageIcon }
}
