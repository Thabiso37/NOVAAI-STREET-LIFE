using UnityEngine;
using UnityEngine.UI;
using TMPro;

public sealed class MissionStatusUI : MonoBehaviour
{
    public static MissionStatusUI Instance { get; private set; }
    [SerializeField] TMP_Text titleText;
    [SerializeField] TMP_Text detailText;
    [SerializeField] GameObject panel;
    [SerializeField] float visibleSeconds = 6f;
    float timer;

    void Awake()
    {
        Instance = this;
        if (panel) panel.SetActive(false);
    }

    void Update()
    {
        if (!panel || !panel.activeSelf) return;
        timer -= Time.deltaTime;
        if (timer <= 0f) panel.SetActive(false);
    }

    public void Show(string title, string detail)
    {
        if (titleText) titleText.text = title;
        if (detailText) detailText.text = detail;
        if (panel) panel.SetActive(true);
        timer = visibleSeconds;
    }
}
