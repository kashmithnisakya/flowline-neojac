# NodePort

A round port on a node's side: click an output port, then another node's input
port, to connect them. It lights while a connection is being made.

Two facing ports sit 35px apart as nodes are first laid out, so below lg each
one's 44px target reaches 5px less outwards and 5px more over its own node.

A port sits at half its node's height, which is half a pixel on a node of an odd
height, and a target of exactly 44px then answers for 43 in Firefox. So below lg
the target is 46px tall (#86).
