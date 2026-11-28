# Gameplay systems

## Wanted level
Place WantedLevelSystem on one scene object. Call WantedLevelSystem.Instance.AddWantedLevel() from gameplay events. Wanted level decays after a quiet period. Add a UI listener to onWantedLevelChanged to display stars.

## Police pursuit
Add a NavMeshAgent and PolicePursuitAI to a police vehicle prefab, assign the player Transform, and bake a connected road NavMesh. This is a basic chase prototype; it does not yet implement patrol routes, road rules, search behaviour, lights/sirens, or vehicle physics integration.

## Missions
Tag the player object as Player and add a trigger collider plus MissionCheckpoint to a destination marker. Add MissionStatusUI to a Canvas object, assign its TMP text fields and panel, then connect mission events in the Inspector. TextMeshPro essentials may need importing in Unity Editor.

These scripts are gameplay foundations and have not been compiled or play-tested in Unity Editor yet.
