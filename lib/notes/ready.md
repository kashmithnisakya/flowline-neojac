# ready

Ready for agents (#291 items 13 and 14): the Agents page's Settings tab lists it for the
workspace and a project's Settings tab for that project. Each item is a fact of the
workspace view and the keys, never a click, like Getting started's (`lib/guide`).

## readyItems

The workspace's list: a key, a place for runs, GitHub, a repository for every active
project, a test command. A project's: a key, its repository, the Contents permission a
pull request needs, a place for runs, a test command. Its repository is the one a run on a
task from no issue clones (`repo_of_project`): its only one, or its main one, so two with
no main one are not ready. The test command shows only where
a role may change code (`GuideView.tests_step`). A key its maker refused is not ready.

## openAgentKey

Every Add key button: the Agents page's Settings tab with that maker's key field open.
On that page it only sends `AGENT_KEY_EVENT`, since the page is mounted already.

## openReady

The door each item's button opens, from any page. The Agents page answers `key` and
`tests` itself and a project's Settings tab `repo`, so neither leaves the page.
