using UnityEngine;
using UnityEngine.AI;

[RequireComponent(typeof(NavMeshAgent))]
public sealed class PolicePursuitAI : MonoBehaviour
{
    [SerializeField] Transform player;
    [SerializeField] float patrolSpeed = 4f;
    [SerializeField] float pursuitSpeed = 9f;
    [SerializeField] float detectionRange = 32f;
    [SerializeField] float loseRange = 65f;
    [SerializeField] float updateRate = 0.3f;
    NavMeshAgent agent;
    float timer;

    void Awake()
    {
        agent = GetComponent<NavMeshAgent>();
        agent.speed = patrolSpeed;
    }

    void Update()
    {
        if (!player || WantedLevelSystem.Instance == null) return;
        int wanted = WantedLevelSystem.Instance.Level;
        if (wanted <= 0) { agent.speed = patrolSpeed; return; }

        float distance = Vector3.Distance(transform.position, player.position);
        if (distance > loseRange && wanted == 1) { agent.speed = patrolSpeed; return; }
        if (distance > detectionRange && !agent.hasPath) return;

        agent.speed = pursuitSpeed + Mathf.Max(0, wanted - 1) * 0.8f;
        timer += Time.deltaTime;
        if (timer >= updateRate)
        {
            timer = 0f;
            agent.SetDestination(player.position);
        }
    }

    public void SetPlayer(Transform target) => player = target;
}
