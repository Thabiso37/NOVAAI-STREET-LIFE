using UnityEngine;
using UnityEngine.Events;

[RequireComponent(typeof(Collider))]
public sealed class MissionCheckpoint : MonoBehaviour
{
    [SerializeField] string missionTitle = "Reach the destination";
    [SerializeField] string instruction = "Enter the marked area";
    [SerializeField] bool completeOnEnter = true;
    [SerializeField] UnityEvent onMissionStarted;
    [SerializeField] UnityEvent onMissionCompleted;
    bool started;
    bool completed;

    void Reset() => GetComponent<Collider>().isTrigger = true;

    void OnTriggerEnter(Collider other)
    {
        if (!other.CompareTag("Player")) return;
        if (!started)
        {
            started = true;
            onMissionStarted?.Invoke();
            MissionStatusUI.Instance?.Show(missionTitle, instruction);
        }
        if (completeOnEnter && !completed) CompleteMission();
    }

    public void CompleteMission()
    {
        if (completed) return;
        completed = true;
        onMissionCompleted?.Invoke();
        MissionStatusUI.Instance?.Show(missionTitle, "MISSION COMPLETE");
    }
}
