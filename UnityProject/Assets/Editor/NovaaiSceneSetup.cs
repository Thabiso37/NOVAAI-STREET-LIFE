#if UNITY_EDITOR
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

public static class NovaaiSceneSetup
{
    [MenuItem("NOVAAI STREET LIFE/Build Starter Scene")]
    public static void BuildStarterScene()
    {
        var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
        scene.name = "Sonderwater_Starter";

        var ground = GameObject.CreatePrimitive(PrimitiveType.Plane);
        ground.name = "Ground";
        ground.transform.localScale = new Vector3(20f, 1f, 40f);
        ground.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.27f, 0.34f, 0.22f));

        var street = new GameObject("Sonderwater R553 Street Greybox");
        street.AddComponent<SebokengStreetBlockout>();

        var player = GameObject.CreatePrimitive(PrimitiveType.Capsule);
        player.name = "Player_GREYBOX_REPLACE_WITH_RIGGED_CHARACTER";
        player.tag = "Player";
        player.transform.position = new Vector3(-3f, 1.05f, -8f);
        player.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.12f, 0.34f, 0.72f));
        Object.DestroyImmediate(player.GetComponent<CapsuleCollider>());
        player.AddComponent<CharacterController>();
        player.AddComponent<ThirdPersonMotor>();
        player.AddComponent<PlayerVehicleInteraction>();

        var cameraObject = new GameObject("Main Camera");
        cameraObject.tag = "MainCamera";
        var camera = cameraObject.AddComponent<Camera>();
        camera.fieldOfView = 62f;
        cameraObject.AddComponent<AudioListener>();
        var rig = cameraObject.AddComponent<ThirdPersonCameraRig>();
        rig.SetTarget(player.transform);
        cameraObject.transform.position = player.transform.position + new Vector3(0f, 4f, -7f);
        cameraObject.transform.LookAt(player.transform.position + Vector3.up * 1.2f);

        var sun = new GameObject("South African Afternoon Sun");
        var light = sun.AddComponent<Light>();
        light.type = LightType.Directional;
        light.intensity = 1.15f;
        sun.transform.rotation = Quaternion.Euler(48f, -32f, 0f);

        var taxi = GameObject.CreatePrimitive(PrimitiveType.Cube);
        taxi.name = "White_Quantum_Taxi_GREYBOX";
        taxi.transform.position = new Vector3(2.6f, 0.85f, -1f);
        taxi.transform.localScale = new Vector3(2f, 1.7f, 4.2f);
        taxi.GetComponent<Renderer>().sharedMaterial = MakeMaterial(Color.white);
        var body = taxi.AddComponent<Rigidbody>();
        body.constraints = RigidbodyConstraints.FreezeRotationX | RigidbodyConstraints.FreezeRotationZ;
        taxi.AddComponent<ArcadeVehicleController>();

        var marker = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
        marker.name = "Mission_Start_Marker";
        marker.transform.position = new Vector3(0f, 0.12f, 18f);
        marker.transform.localScale = new Vector3(2.2f, 0.12f, 2.2f);
        marker.GetComponent<Renderer>().sharedMaterial = MakeMaterial(new Color(0.95f, 0.72f, 0.12f));
        marker.GetComponent<Collider>().isTrigger = true;
        marker.AddComponent<MissionCheckpoint>();

        var wanted = new GameObject("Wanted Level System");
        wanted.AddComponent<WantedLevelSystem>();

        EditorSceneManager.SaveScene(scene, "Assets/Scenes/Sonderwater_Starter.unity");
        AssetDatabase.SaveAssets();
        Selection.activeGameObject = player;
        EditorUtility.DisplayDialog("NOVAAI STREET LIFE",
            "Starter scene created. This is a greybox: capsule person, blockout buildings and a placeholder taxi. Replace these with licensed rigged models and detailed environment assets for the realistic target.", "OK");
    }

    static Material MakeMaterial(Color color)
    {
        var shader = Shader.Find("Universal Render Pipeline/Lit");
        if (shader == null) shader = Shader.Find("Standard");
        var material = new Material(shader);
        material.color = color;
        return material;
    }
}
#endif
