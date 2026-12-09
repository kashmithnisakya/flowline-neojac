# server

The MCP endpoint, POST /mcp: how an AI client outside Flowline reads a
workspace and works its tasks. One request is one JSON-RPC message and one
JSON answer; nothing is kept between requests and nothing is streamed. The
caller is an access token (services/mcp/tokens), so the route runs for no
signed-in caller and finds its workspace from the token.

## MCP_VERSION

The revision whose rules the route holds a request to when its
MCP-Protocol-Version header names it: stateless, with Mcp-Method and Mcp-Name
headers and a `_meta` on every request.

## LEGACY_VERSIONS

The older revisions, which begin with `initialize`. A request that names one
of them, or names none, is answered in their shape. No session id is issued,
so those calls stand alone too.

## CALLS_PER_MINUTE

Counted for each token by the project's limits plugin, which counts in an
instance's memory: two instances count apart.

## origin_allowed

A request from a browser says which site it comes from. One from another
site is refused unless FLOWLINE_MCP_ORIGINS names it; one with no Origin (a
client that is no browser) passes, and so does the app's own origin.

## header_name

An Mcp-Name a client could not send as it is comes as `=?base64?...?=`.

## headers_problem

Why a 2026-07-28 request's headers do not say what its body does, or "". The
headers are there so that what stands in front of the server can route and
refuse without reading the body, so a mismatch is refused, not forgiven.

## tool_result

A tool's outcome as the protocol's result: its data as JSON text and as
structured content, or its one sentence with `isError`.

## dispatch

The methods. An older client's unknown method is a JSON-RPC error in a 200,
as its revision expects; a 2026-07-28 one is a 404.

## mcp_post

The checks in order: size, origin, token, limit, revision, JSON-RPC, then for
2026-07-28 the headers and `_meta`. The token is checked before the body is
read as JSON, so an unknown caller learns nothing of what the route accepts.
A notification is taken and answered 202.

## mcp_get

GET and DELETE are 405: there is no stream to open and no session to end.
