using UnityEngine;

// Lightweight, performance-conscious South African township street blockout.
// Geometry is deliberately procedural placeholder art, not a surveyed or photorealistic map.
public sealed class SebokengStreetBlockout : MonoBehaviour
{
    [SerializeField, Range(4, 14)] int housePairs = 9;
    [SerializeField, Min(12f)] float spacing = 18f;
    [SerializeField] bool buildOnStart = true;

    Material asphalt, concrete, roadPaint, wallA, wallB, roof, glass, door, metal, foliage, trunk, sign;

    void Start() { if (buildOnStart && transform.childCount == 0) Build(); }

    [ContextMenu("Build Street Blockout")]
    public void Build()
    {
        for (int i = transform.childCount - 1; i >= 0; i--)
        {
            var child = transform.GetChild(i);
            if (Application.isPlaying) Destroy(child.gameObject);
            else DestroyImmediate(child.gameObject);
        }

        asphalt = Mat(new Color(0.105f, 0.115f, 0.12f));
        concrete = Mat(new Color(0.43f, 0.42f, 0.39f));
        roadPaint = Mat(new Color(0.88f, 0.84f, 0.68f));
        roof = Mat(new Color(0.19f, 0.20f, 0.21f));
        glass = Mat(new Color(0.12f, 0.22f, 0.25f));
        door = Mat(new Color(0.24f, 0.16f, 0.11f));
        metal = Mat(new Color(0.16f, 0.17f, 0.17f));
        foliage = Mat(new Color(0.16f, 0.29f, 0.13f));
        trunk = Mat(new Color(0.25f, 0.17f, 0.10f));
        sign = Mat(new Color(0.83f, 0.68f, 0.16f));
        wallA = Mat(new Color(0.70f, 0.62f, 0.48f));
        wallB = Mat(new Color(0.62f, 0.66f, 0.61f));

        float length = housePairs * spacing + 35f;
        Box("R553 asphalt carriageway", new Vector3(0f, -0.12f, 0f), new Vector3(13f, 0.2f, length), asphalt);
        Box("West concrete pavement", new Vector3(-7.8f, 0.015f, 0f), new Vector3(2.5f, 0.25f, length), concrete);
        Box("East concrete pavement", new Vector3(7.8f, 0.015f, 0f), new Vector3(2.5f, 0.25f, length), concrete);
        Box("West road edge", new Vector3(-6.35f, 0.012f, 0f), new Vector3(0.12f, 0.025f, length), roadPaint);
        Box("East road edge", new Vector3(6.35f, 0.012f, 0f), new Vector3(0.12f, 0.025f, length), roadPaint);

        for (int i = 0; i < housePairs * 3; i++)
        {
            float z = -length * 0.46f + i * (length * 0.92f / (housePairs * 3 - 1));
            Box("Broken centre line " + i, new Vector3(0f, 0.015f, z), new Vector3(0.13f, 0.035f, 2.3f), roadPaint);
        }

        for (int i = 0; i < housePairs; i++)
        {
            float z = (i - housePairs / 2f) * spacing;
            MakeHouse("Sonderwater home west " + i, new Vector3(-14f, 0f, z), i % 3 == 0 ? wallB : wallA, i);
            MakeHouse("Sonderwater home east " + i, new Vector3(14f, 0f, z + spacing * 0.35f), i % 2 == 0 ? wallA : wallB, i + 1);
            if (i % 2 == 0)
            {
                MakeStreetLight(new Vector3(-6.3f, 0f, z + 5f));
                MakeStreetLight(new Vector3(6.3f, 0f, z - 4f));
            }
            if (i % 3 == 1) MakeTree(new Vector3(-9.6f, 0f, z + 3f));
            if (i % 3 == 2) MakeTree(new Vector3(9.6f, 0f, z - 3f));
        }

        MakeShop(new Vector3(-20f, 0f, -length * 0.43f));
        MakeMall(new Vector3(23f, 0f, length * 0.43f));
        Box("Distant veld terrain", new Vector3(0f, -1.15f, 0f), new Vector3(190f, 1f, length + 100f), Mat(new Color(0.24f, 0.31f, 0.19f)));
    }

    void MakeHouse(string label, Vector3 p, Material wall, int variation)
    {
        float width = 7.4f, depth = 8.5f, height = 3.5f + (variation % 3) * 0.25f;
        Box(label + " plaster walls", p + new Vector3(0f, height * 0.5f, 0f), new Vector3(width, height, depth), wall);
        Box(label + " flat roof", p + new Vector3(0f, height + 0.13f, 0f), new Vector3(width + 0.25f, 0.26f, depth + 0.25f), roof);

        float frontZ = p.z - depth * 0.5f - 0.035f;
        Box(label + " front door", new Vector3(p.x - 1.35f, 1.05f, frontZ), new Vector3(1.0f, 2.1f, 0.08f), door);
        Box(label + " front window left", new Vector3(p.x + 1.15f, 2.05f, frontZ), new Vector3(1.55f, 1.15f, 0.09f), glass);
        Box(label + " front window right", new Vector3(p.x + 2.75f, 2.05f, frontZ), new Vector3(0.9f, 1.15f, 0.09f), glass);
        Box(label + " window sill", new Vector3(p.x + 1.15f, 1.46f, frontZ - 0.05f), new Vector3(1.7f, 0.1f, 0.18f), concrete);

        // Small front yard, low boundary wall and a simple sliding gate.
        float yardZ = p.z - depth * 0.5f - 2.2f;
        Box(label + " front yard", new Vector3(p.x, 0.06f, yardZ), new Vector3(width + 1.5f, 0.12f, 3.5f), Mat(new Color(0.38f, 0.35f, 0.27f)));
        Box(label + " boundary left", new Vector3(p.x - 4.1f, 0.55f, yardZ), new Vector3(0.22f, 1.1f, 3.6f), concrete);
        Box(label + " boundary right", new Vector3(p.x + 4.1f, 0.55f, yardZ), new Vector3(0.22f, 1.1f, 3.6f), concrete);
        Box(label + " boundary front", new Vector3(p.x, 0.5f, yardZ - 1.75f), new Vector3(8.2f, 1.0f, 0.18f), concrete);
        Box(label + " metal gate", new Vector3(p.x, 0.75f, yardZ - 1.84f), new Vector3(2.2f, 1.5f, 0.12f), metal);
    }

    void MakeShop(Vector3 p)
    {
        Material shopWall = Mat(new Color(0.72f, 0.66f, 0.49f));
        Box("Local spaza shop", p + new Vector3(0f, 2.3f, 0f), new Vector3(12f, 4.6f, 9f), shopWall);
        Box("Shop flat roof", p + new Vector3(0f, 4.68f, 0f), new Vector3(12.3f, 0.25f, 9.3f), roof);
        Box("Shop security shutter", p + new Vector3(-1.4f, 1.55f, -4.56f), new Vector3(3.2f, 2.7f, 0.12f), metal);
        Box("Shop glass entrance", p + new Vector3(2.3f, 1.5f, -4.57f), new Vector3(1.6f, 2.8f, 0.1f), glass);
        Box("Spaza signboard", p + new Vector3(0f, 4.0f, -4.68f), new Vector3(7.4f, 0.65f, 0.18f), sign);
    }

    void MakeMall(Vector3 p)
    {
        Material mallWall = Mat(new Color(0.57f, 0.59f, 0.57f));
        Box("Evaton Mall landmark shell", p + new Vector3(0f, 4.5f, 0f), new Vector3(30f, 9f, 20f), mallWall);
        Box("Mall roof", p + new Vector3(0f, 9.1f, 0f), new Vector3(30.5f, 0.35f, 20.5f), roof);
        Box("Mall front glass band", p + new Vector3(0f, 3.4f, -10.08f), new Vector3(23f, 3.5f, 0.16f), glass);
        Box("Mall entrance canopy", p + new Vector3(0f, 5.6f, -11.4f), new Vector3(13f, 0.35f, 3f), roof);
        for (int x = -5; x <= 5; x += 2)
            Box("Mall facade column " + x, p + new Vector3(x * 2.2f, 3.2f, -10.25f), new Vector3(0.35f, 6.4f, 0.45f), concrete);
        Box("Mall landmark sign", p + new Vector3(0f, 7.4f, -10.3f), new Vector3(8f, 0.8f, 0.2f), sign);
    }

    void MakeStreetLight(Vector3 p)
    {
        var pole = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
        pole.name = "Streetlight pole";
        pole.transform.SetParent(transform, false);
        pole.transform.localPosition = p + Vector3.up * 3f;
        pole.transform.localScale = new Vector3(0.09f, 3f, 0.09f);
        pole.GetComponent<Renderer>().sharedMaterial = metal;
        Box("Streetlight arm", p + new Vector3(0.55f, 5.8f, 0f), new Vector3(1.2f, 0.08f, 0.08f), metal);
        Box("Streetlight head", p + new Vector3(1.1f, 5.72f, 0f), new Vector3(0.42f, 0.16f, 0.3f), sign);
    }

    void MakeTree(Vector3 p)
    {
        var stem = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
        stem.name = "Roadside tree trunk";
        stem.transform.SetParent(transform, false);
        stem.transform.localPosition = p + Vector3.up * 1.1f;
        stem.transform.localScale = new Vector3(0.22f, 1.1f, 0.22f);
        stem.GetComponent<Renderer>().sharedMaterial = trunk;
        var crown = GameObject.CreatePrimitive(PrimitiveType.Sphere);
        crown.name = "Roadside tree canopy";
        crown.transform.SetParent(transform, false);
        crown.transform.localPosition = p + Vector3.up * 2.8f;
        crown.transform.localScale = new Vector3(2.1f, 2.4f, 2.1f);
        crown.GetComponent<Renderer>().sharedMaterial = foliage;
    }

    void Box(string label, Vector3 position, Vector3 size, Material material)
    {
        var obj = GameObject.CreatePrimitive(PrimitiveType.Cube);
        obj.name = label;
        obj.transform.SetParent(transform, false);
        obj.transform.localPosition = position;
        obj.transform.localScale = size;
        obj.GetComponent<Renderer>().sharedMaterial = material;
    }

    static Material Mat(Color color)
    {
        var shader = Shader.Find("Universal Render Pipeline/Lit");
        if (shader == null) shader = Shader.Find("Standard");
        var material = new Material(shader) { color = color };
        return material;
    }
}
