impl is_pr_link(link: str) -> bool {
    url = link.strip();
    if not (url.startswith("https://") or url.startswith("http://")) or " " in url {
        return False;
    }
    parts = url.split("/pull/");
    if len(parts) < 2 or "/" not in parts[0][8:] {
        return False;
    }
    tail = parts[len(parts) - 1];
    return len(tail) > 0 and tail[0] >= "0" and tail[0] <= "9";
}
