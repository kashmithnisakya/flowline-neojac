impl LineWires(drawn: list[dict[str, any]]) -> JsxElement {
    return <>
        <svg
            width={1}
            height={1}
            className="absolute left-0 top-0 overflow-visible"
            style={{"pointerEvents": "none"}}
            aria-hidden="true"
        >
            {
                for one in drawn {
                    <g key={one["key"]} data-wire={one["key"]} className={one["tone"]}>
                        <path
                            d={one["d"]}
                            fill="none"
                            stroke="currentColor"
                            strokeWidth={one["width"]}
                            strokeLinecap="round"
                        />
                        <path d={one["arrow"]} fill="currentColor" stroke="none" />
                    </g>
                }
            }
        </svg>
        {
            for one in drawn {
                <div key={"label-" + one["key"]}>
                    {
                        if one["said"]["text"] {
                            <EdgeChip
                                key="lab"
                                bare={True}
                                text={one["said"]["text"]}
                                left={float(one["lx"])}
                                top={float(one["ly"])}
                                width={float(one["lw"])}
                                wire={one["key"]}
                                route={one["said"]["route"]}
                                label={one["said"]["label"]}
                                carries={one["said"]["tag"]}
                                moves={one["said"]["note"]}
                                lit={one["lit"]}
                            />
                        }
                    }
                </div>
            }
        }
    </>;
}
