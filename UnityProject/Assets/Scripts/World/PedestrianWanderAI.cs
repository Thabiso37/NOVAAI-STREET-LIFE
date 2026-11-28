using UnityEngine;
using UnityEngine.AI;

[RequireComponent(typeof(NavMeshAgent))]
public sealed class PedestrianWanderAI : MonoBehaviour
{
    [SerializeField] float wanderRadius = 18f;
    [SerializeField] float waitAtDestination = 2f;
    [SerializeField] float walkSpeed = 1.35f;
    [SerializeField] Animator animator;
    NavMeshAgent agent;
    float waitTimer;

    void Awake()
    {
        agent = GetComponent<NavMeshAgent>();
        agent.speed = walkSpeed;
        agent.stoppingDistance = 0.5f;
        if (!animator) animator = GetComponentInChildren<Animator>();
    }

    void Start() => ChooseDestination();

    void Update()
    {
        if (agent.pathPending) return;
        bool moving = agent.hasPath && agent.remainingDistance > agent.stoppingDistance;
        if (animator) animator.SetFloat("Speed", moving ? agent.velocity.magnitude : 0f);
        if (moving) { waitTimer = waitAtDestination; return; }
        waitTimer -= Time.deltaTime;
        if (waitTimer <= 0f) ChooseDestination();
    }

    void ChooseDestination()
    {
        Vector3 random = transform.position + Random.insideUnitSphere * wanderRadius;
        if (NavMesh.SamplePosition(random, out NavMeshHit hit, wanderRadius, NavMesh.AllAreas))
            agent.SetDestination(hit.position);
        waitTimer = waitAtDestination;
    }
}
