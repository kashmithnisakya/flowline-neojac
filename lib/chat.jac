"""The chat in the browser: the walkers it calls, the chat this browser has open, and
its events as turns."""

import from stdjac { decode }

glob:pub CHAT_EVENT: str = "flowline:chat",
         CHAT_FLIP_EVENT: str = "flowline:chat-flip",
         CHAT_STATE_EVENT: str = "flowline:chat-state",
         CHAT_KEY: str = "flowline-chat";

glob CHAT_EVENTS_AT_ONCE: int = 500,
     LATER: int = 1000000000;

obj:pub ChatTurn {
    has ask: ChatAsk,
        moments: list[RunMoment] = [],
        end: str = "",
        over: bool = False;
}

obj:pub ChatReply {
    has ok: bool,
        chat: ChatView | None = None,
        message: str = "";
}

def:pub openChat(prompt: str = "");
def:pub flipChat;
def:pub chatShown -> bool;
def:pub tellChatShown(open: bool);
def:pub keptChat -> str;
def:pub keepChat(chatId: str);
def:pub chatState(chat: ChatView | None) -> str;
def:pub endText(status: str) -> str;
def:pub chatTurns(chat: ChatView, rows: list[RunEventView]) -> list[ChatTurn];
def replyOf(result: any) -> ChatReply;
async def:pub chatAfter(chatId: str, after: int) -> ChatPage | None;
async def:pub startChat(text: str, projectId: str, withRepo: bool) -> ChatReply;
async def:pub sendChat(chatId: str, text: str) -> ChatReply;
async def:pub stopChat(chatId: str) -> ChatReply;
def:pub changedTasks(rows: list[RunEventView]) -> bool;
def:pub tellTasksChanged;
async def:pub listChats -> list[ChatLine];
