# Bilingual drafts for team review

Build [English](../../main.tex) and [Chinese](../../main-zh.tex) separately. Build instructions are in [BUILDING.txt](../../BUILDING.txt).
The root PDFs are for internal review. Match the page links in Table 2 across both editions.
The member snapshots, run IDs, code and data paths are in the engineering evidence index.
Standalone previews in the member folders have their own numbering. Read the root PDF for the integrated text.

## Checks before submission

- Confirm the group number, author names and IDs in [metadata.tex](../../metadata.tex). Replace the internal title, date, header and filename only when the team approves the final copy.
- In [vehicle-tests.tex](vehicle-tests.tex), record E-to-F attempts, completed runs, failures, interventions and the start and end positions of all remote and autonomous segments. A manual stop on 14 December and a stop request on 15 December do not tell us where steering was remote. Match each trial to the deployed revision, settings and clock. The archived implementation predates bend sampling. Record measured energy for successful and failed trials if available.
- In [contributions.tex](contributions.tex), complete Appendix A from each member's actual work, paths and commit evidence. Check the peer assessment form, including attribution of the structural analysis. Archiving a file does not by itself identify its analyst.
- Keep [vision-only.tex](vision-only.tex) disabled until the team can supply recognition frames, control logic and real trials with infrared steering disabled. Table 2 separates camera-assisted turns, replay evidence and the mixed-sensor R6g trial. Only the first of these demonstrates taking turns on the vehicle with the camera and infrared probes together.
- Confirm the four-channel output levels and interface separately from the confirmed X5 5 V supply. Verify local wall thickness and mating clearances against the CAD models before claiming manufacturing compliance. Check the floor plan against a survey before claiming precise coverage.
- Each author should edit and verify the technical text, references and [AI declaration](declaration.tex), including any further tools used. Rebuild, inspect the PDF and recheck the final body length with the new test material.
