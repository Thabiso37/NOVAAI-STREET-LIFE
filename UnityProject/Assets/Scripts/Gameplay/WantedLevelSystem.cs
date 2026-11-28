using UnityEngine;
using UnityEngine.Events;

public sealed class WantedLevelSystem : MonoBehaviour
{
    public static WantedLevelSystem Instance { get; private set; }
    [SerializeField, Range(0, 5)] int wantedLevel;
    [SerializeField] float decayDelay = 35f;
    [SerializeField] float decayInterval = 18f;
    [SerializeField] UnityEvent<int> onWantedLevelChanged;
    float quietTimer;
    float decayTimer;

    public int Level => wantedLevel;

    void Awake()
    {
        if (Instance != null && Instance != this) { Destroy(gameObject); return; }
        Instance = this;
    }

    void Update()
    {
        if (wantedLevel <= 0) return;
        quietTimer += Time.deltaTime;
        if (quietTimer < decayDelay) return;
        decayTimer += Time.deltaTime;
        if (decayTimer >= decayInterval)
        {
            decayTimer = 0f;
            SetLevel(wantedLevel - 1);
        }
    }

    public void AddWantedLevel(int amount = 1)
    {
        quietTimer = 0f;
        decayTimer = 0f;
        SetLevel(wantedLevel + Mathf.Max(1, amount));
    }

    public void ClearWantedLevel()
    {
        quietTimer = 0f;
        decayTimer = 0f;
        SetLevel(0);
    }

    void SetLevel(int value)
    {
        int next = Mathf.Clamp(value, 0, 5);
        if (next == wantedLevel) return;
        wantedLevel = next;
        onWantedLevelChanged?.Invoke(wantedLevel);
    }
}
