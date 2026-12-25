impl GrowText(**props: any) -> JsxElement {
    has boxRef: Ref[any] = Ref(),
        wideRef: Ref[any] = Ref();
    attrs: dict[str, any] = {**props};
    def fitBox {
        box: any = boxRef.current;
        if box {
            box.style.height = "auto";
            box.style.height = str(box.scrollHeight) + "px";
        }
    }
    useLayoutEffect(lambda { fitBox(); }, [attrs.get("value", "")]);
    useEffect(
        lambda -> any {
            w: any = window;
            box: any = boxRef.current;
            watch: any = None;
            if box and w.ResizeObserver {
                watch = new(
                    w.ResizeObserver,
                    lambda {
                        wide = int(box.clientWidth);
                        if wide != wideRef.current {
                            wideRef.current = wide;
                            w.requestAnimationFrame(lambda { fitBox(); });
                        }
                    },
                );
                watch.observe(box);
            }
            return lambda {
                if watch {
                    watch.disconnect();
                }
            };
        },
        [],
    );
    return <textarea
        {...attrs}
        ref={boxRef}
        rows={1}
        className={"block w-full resize-none overflow-hidden border-0 bg-transparent outline-none placeholder:text-text-tertiary " + str(attrs.get("className", ""))}
    />;
}
