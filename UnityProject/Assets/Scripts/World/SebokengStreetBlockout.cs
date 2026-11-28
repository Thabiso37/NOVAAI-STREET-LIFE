using UnityEngine;

// Creates a lightweight greybox street for early layout testing.
// Replace every primitive with licensed/original art before presenting it as a realistic town.
public sealed class SebokengStreetBlockout : MonoBehaviour
{
    [SerializeField] int housePairs = 9;
    [SerializeField] float spacing = 18f;
    [SerializeField] bool buildOnStart = true;

    void Start() { if (buildOnStart) Build(); }

    [ContextMenu("Build Street Blockout")]
    public void Build()
    {
        for (int i = transform.childCount - 1; i >= 0; i--)
        {
            var child = transform.GetChild(i);
            if (Application.isPlaying) Destroy(child.gameObject);
            else DestroyImmediate(child.gameObject);
        }

        Make("R553-style asphalt", new Vector3(0f, -0.12f, 0f), new Vector3(12f, 0.2f, housePairs * spacing + 35f), new Color(0.16f, 0.17f, 0.18f));
        Make("West pavement", new Vector3(-7.2f, 0.02f, 0f), new Vector3(2.4f, 0.25f, housePairs * spacing + 35f), new Color(0.48f, 0.46f, 0.42f));
        Make("East pavement", new Vector3(7.2f, 0.02f, 0f), new Vector3(2.4f, 0.25f, housePairs * spacing + 35f), new Color(0.48f, 0.46f, 0.42f));
        for (int i = 0; i < housePairs; i++)
        {
            float z = (i - housePairs / 2f) * spacing;
            Make("Centre lane dash " + i, new Vector3(0f, 0.015f, z), new Vector3(0.12f, 0.035f, 4.2f), Color.white);
            MakeBuilding("Sonderwater home west " + i, new Vector3(-13f, 0f, z), new Vector3(8f, Random.Range(3.2f, 4.4f), 9f));
            MakeBuilding("Sonderwater home east " + i, new Vector3(13f, 0f, z + spacing * 0.35f), new Vector3(8f, Random.Range(3.2f, 4.4f), 9f));
        }
        MakeBuilding("Local shop blockout", new Vector3(-18f, 0f, -housePairs * spacing * 0.5f - 10f), new Vector3(12f, 5f, 10f));
        MakeBuilding("Mall landmark blockout", new Vector3(22f, 0f, housePairs * spacing * 0.5f + 18f), new Vector3(28f, 8f, 20f));
        Make("Distant terrain", new Vector3(0f, -1.1f, 0f), new Vector3(180f, 1f, housePairs * spacing + 100f), new Color(0.28f, 0.34f, 0.22f));
    }

    void MakeBuilding(string label, Vector3 position, Vector3 size)
    {
        var obj = GameObject.CreatePrimitive(PrimitiveType.Cube);
        obj.name = label;
        obj.transform.SetParent(transform, false);
        obj.transform.localPosition = position + Vector3.up * (size.y * 0.5f);
        obj.transform.localScale = size;
        var renderer = obj.GetComponent<Renderer>();
        renderer.sharedMaterial = new Material(Shader.Find("Universal Render Pipeline/Lit"));
        renderer.sharedMaterial.color = new Color(Random.Range(0.55f, 0.8f), Random.Range(0.48f, 0.68f), Random.Range(0.38f, 0.58f));
    }

    void Make(string label, Vector3 position, Vector3 size, Color color)
    {
        var obj = GameObject.CreatePrimitive(PrimitiveType.Cube);
        obj.name = label;
        obj.transform.SetParent(transform, false);
        obj.transform.localPosition = position;
        obj.transform.localScale = size;
        var material = new Material(Shader.Find("Universal Render Pipeline/Lit"));
        material.color = color;
        obj.GetComponent<Renderer>().sharedMaterial = material;
    }
}
