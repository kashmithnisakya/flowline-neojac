# SectionPanel

One section of the Settings window: its header, then one white group that
holds the section's rows. The header sits above the group, so where a title
is drawn never depends on what the group holds (#81). `flush` lays a table
with its own surface straight into the group, so a row runs edge to edge; it
also clips the group, so a control at its edge draws its focus ring inside. `apart`
draws no group: the GitHub section's connection and each repository are cards
of their own (#272), a gap between them.
