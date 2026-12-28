# Select a subagent model

Read this before presenting model choices or validating an explicitly requested model. Skip discovery of form options when all model choices are already answered.

1. On OpenCode, run the read-only favorites helper on the active OpenCode host, resolving `<skill-dir>` from the calling `SKILL.md`:
   ```sh
   "<skill-dir>/../_shared/scripts/opencode-favorites.sh"
   ```
   Each output line is an exact `providerID/modelID` in saved order. The helper reads only `favorite` in OpenCode's model state. An error means the list is unavailable; empty output on success means there are no favorites.
2. Check the live chat catalog for the active project and the launcher that will run the children. In OpenCode Code Mode, use `opencode.models` with `type: "chat"` and `all: true`; follow `next` offsets for older models and compare exact returned IDs, including the provider. Keep only favorites available to the launcher, in favorite order. Never infer favorites from recent models or catalog ordering.
3. Put each eligible favorite in the model tab as a selectable option labelled with the full `providerID/modelID`. If a client clips labels, use distinct short labels and put the exact IDs in the descriptions; show the full mapping above the form if descriptions are hidden. For custom models or variants, tell users to enter `providerID/modelID[#variant]` via native custom input. If discovery or the runtime is unavailable, say the favorites list is unavailable; if filtering leaves none, say there are no eligible favorites. Keep inheritance and exact custom input where the launcher supports them. When no form is available, ask for the same choices in chat.
4. Before dispatch, validate every exact selection against the live chat catalog and the launcher's capabilities, including any requested variant. With another runtime, use its own live model validation where supported. Pass the selected reference through the launcher's model override (OpenCode: `subagent.model`); omit that field for inheritance and use a child agent that inherits the current model. Do not substitute a model or drop a variant. If the model, variant, or inheritance cannot be honored, say why and ask for a supported choice before launching.
