impl wasConnected -> bool {
    try {
        return localStorage.getItem(GITHUB_KEY) == "1";
    } except Exception as e {
        return False;
    }
}

impl GithubFrame -> JsxElement {
    if wasConnected() {
        return <div aria-busy="true" className="flex flex-col gap-3">
            <div
                className="surface flex min-h-16 items-center gap-3 bg-bg-elevated px-4 py-3"
            >
                <Skeleton className="size-8 shrink-0 rounded-full" />
                <div className="flex flex-col gap-2">
                    <Skeleton className="h-3.5 w-28" />
                    <Skeleton className="h-3 w-48" />
                </div>
                <Skeleton className="ml-auto h-8 w-24 rounded-md" />
            </div>
            <div className="surface bg-bg-elevated">
                <div className="flex min-h-16 items-center gap-4 px-4 py-2">
                    <Skeleton className="h-4 w-48" />
                    <Skeleton className="ml-auto h-8 w-28 rounded-md" />
                </div>
                <div className="flex flex-col gap-4 border-t p-4">
                    {
                        for i in [0, 1, 2] {
                            <div
                                key={"flip" + str(i)}
                                className="flex items-center gap-4"
                            >
                                <Skeleton
                                    className={"h-3.5 " + ("w-56" if i else "w-40")}
                                />
                                <Skeleton
                                    className="ml-auto h-[18px] w-8 rounded-full"
                                />
                            </div>
                        }
                    }
                </div>
            </div>
        </div>;
    }
    return <div aria-busy="true" className={"surface bg-bg-elevated " + FLUSH}>
        <div
            className="surface grid gap-8 p-6 md:grid-cols-[minmax(0,1.1fr)_minmax(0,1fr)] md:gap-0 md:p-0"
        >
            <div className="flex flex-col items-start gap-4 md:p-6">
                <Skeleton className="size-7 rounded-full" />
                <div className="flex h-[30px] items-center">
                    <Skeleton className="h-5 w-72 max-w-full" />
                </div>
                <div className="flex w-full flex-col gap-4 pl-6">
                    <Skeleton className="h-3.5 w-64 max-w-full" />
                    <Skeleton className="h-3.5 w-56 max-w-full" />
                    <Skeleton className="h-3.5 w-72 max-w-full" />
                </div>
                <Skeleton className="h-8 w-36 rounded-md" />
            </div>
            <div className="border-t pt-6 md:border-t-0 md:border-l md:p-6">
                <Skeleton className="h-3.5 w-44" />
                <div className="mt-2 flex flex-col">
                    {
                        for i in [0, 1, 2] {
                            <div
                                key={"perm" + str(i)}
                                className="flex items-center border-b py-3 last:border-b-0"
                            >
                                <Skeleton
                                    className={"h-3.5 " + ("w-3/4" if i else "w-2/3")}
                                />
                            </div>
                        }
                    }
                </div>
                <Skeleton className="mt-3 h-3 w-56" />
                <Skeleton className="mt-2 h-3 w-48" />
            </div>
        </div>
    </div>;
}
