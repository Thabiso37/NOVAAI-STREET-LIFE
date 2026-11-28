# First street blockout

Add an empty GameObject named StreetBlockout and attach SebokengStreetBlockout. It generates a temporary road, pavements, simple house/shop/mall volumes and lane markings for scale testing. These are deliberately greybox placeholders, not realistic finished buildings or an accurate survey of Sonderwater or the R553.


## Pedestrians
Create a rigged character prefab with a NavMeshAgent and PedestrianWanderAI. Bake a NavMesh for walkable pavements in the Unity Editor. Assign an Animator with a float parameter named Speed if you want movement animation.

## Traffic
Create a vehicle prefab with a NavMeshAgent and WaypointTrafficAI. Add waypoint transforms along a baked road NavMesh, then assign them in route order. The simple forward ray sensor is only a prototype obstacle check; it is not production traffic simulation or safe driving logic.

## Minimap camera
Create a second camera, set its depth above the main camera, use an orthographic projection and a small viewport rectangle. Attach FollowTargetMinimap and assign the player. A circular mask and player marker must be created in a Canvas by the UI artist.
