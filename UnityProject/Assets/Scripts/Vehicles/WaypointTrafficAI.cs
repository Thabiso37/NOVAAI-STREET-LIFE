using UnityEngine;
using UnityEngine.AI;

[RequireComponent(typeof(NavMeshAgent))]
public sealed class WaypointTrafficAI : MonoBehaviour
{
    [SerializeField] Transform[] route;
    [SerializeField] float cruiseSpeed = 8f;
    [SerializeField] float waypointRadius = 4f;
    [SerializeField] float stoppingDistance = 5f;
    [SerializeField] LayerMask obstacleMask = ~0;
    [SerializeField] float sensorHeight = 0.8f;
    [SerializeField] float sensorLength = 10f;
    NavMeshAgent agent;
    int index;

    void Awake()
    {
        agent = GetComponent<NavMeshAgent>();
        agent.speed = cruiseSpeed;
        agent.acceleration = 5f;
        agent.angularSpeed = 90f;
        agent.stoppingDistance = 1.5f;
    }

    void Start() => SetNextDestination();

    void Update()
    {
        if (route == null || route.Length == 0) return;
        bool blocked = Physics.Raycast(transform.position + Vector3.up * sensorHeight,
            transform.forward, out RaycastHit hit, sensorLength, obstacleMask, QueryTriggerInteraction.Ignore)
            && hit.transform != transform && !hit.transform.IsChildOf(transform);

        agent.isStopped = blocked && hit.distance < stoppingDistance;
        if (!agent.isStopped && !agent.pathPending && agent.remainingDistance <= waypointRadius)
            SetNextDestination();
    }

    void SetNextDestination()
    {
        if (route == null || route.Length == 0) return;
        Transform point = route[index];
        if (point) agent.SetDestination(point.position);
        index = (index + 1) % route.Length;
    }
}
