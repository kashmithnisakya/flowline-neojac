impl RoleTable(waiting: bool, rowsHint: int, tallHint: int, children: any = None) -> JsxElement {
    return <div style={{"minHeight": (str(tallHint) + "px") if waiting else "0"}}>
        <table className="data-table table-fixed" data-role-table="true" aria-busy={waiting}>
            <thead>
                <tr>
                    <th className="w-2/5">Role</th>
                    <th>Owns</th>
                    {
                        for c in AI_RESPONSIBILITIES {
                            <th key={c["key"]} className="w-28">{c["name"]}</th>
                        }
                    }
                </tr>
            </thead>
            <tbody>
                {
                    for i in range(rowsHint if waiting else 0) {
                        <tr key={"wait" + str(i)}>
                            <td>
                                <div className="flex h-5 items-center">
                                    <Skeleton
                                        className={"h-3.5 " + ("w-24" if i % 2 else "w-32")}
                                    />
                                </div>
                            </td>
                            <td>
                                <div className="flex h-5 items-center">
                                    <Skeleton
                                        className={"h-3.5 " + ("w-28" if i % 2 else "w-20")}
                                    />
                                </div>
                            </td>
                            {
                                for c in AI_RESPONSIBILITIES {
                                    <td key={c["key"]}>
                                        <Skeleton className="h-[14px] w-6 rounded-full" />
                                    </td>
                                }
                            }
                        </tr>
                    }
                }
                {children}
            </tbody>
        </table>
    </div>;
}
