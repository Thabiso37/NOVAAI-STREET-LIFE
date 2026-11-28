using UnityEngine;
using UnityEngine.InputSystem;

[RequireComponent(typeof(Rigidbody))]
public sealed class ArcadeVehicleController : MonoBehaviour
{
    [Header("Driving")]
    [SerializeField] float acceleration = 18f;
    [SerializeField] float reverseAcceleration = 9f;
    [SerializeField] float maxSpeed = 23f;
    [SerializeField] float steeringPower = 85f;
    [SerializeField] float brakeStrength = 5f;
    [Header("Visual wheels (optional)")]
    [SerializeField] Transform[] frontWheels;
    Rigidbody body;
    float throttle;
    float steer;
    bool braking;
    bool playerDriving;

    void Awake()
    {
        body = GetComponent<Rigidbody>();
        body.mass = 1250f;
        body.interpolation = RigidbodyInterpolation.Interpolate;
        body.centerOfMass = new Vector3(0f, -0.45f, 0.05f);
    }

    void FixedUpdate()
    {
        if (!playerDriving) return;
        float speedForward = Vector3.Dot(body.velocity, transform.forward);
        float force = throttle >= 0f ? acceleration : reverseAcceleration;
        if (Mathf.Abs(speedForward) < maxSpeed || Mathf.Sign(throttle) != Mathf.Sign(speedForward))
            body.AddForce(transform.forward * throttle * force, ForceMode.Acceleration);

        float speedFactor = Mathf.Clamp01(body.velocity.magnitude / 2f);
        float direction = speedForward >= 0f ? 1f : -1f;
        body.MoveRotation(body.rotation * Quaternion.Euler(0f, steer * steeringPower * speedFactor * direction * Time.fixedDeltaTime, 0f));
        if (braking) body.velocity = Vector3.Lerp(body.velocity, Vector3.zero, brakeStrength * Time.fixedDeltaTime);
    }

    void Update()
    {
        if (!playerDriving || Keyboard.current == null) return;
        throttle = (Keyboard.current.wKey.isPressed || Keyboard.current.upArrowKey.isPressed ? 1f : 0f)
                 - (Keyboard.current.sKey.isPressed || Keyboard.current.downArrowKey.isPressed ? 1f : 0f);
        steer = (Keyboard.current.dKey.isPressed || Keyboard.current.rightArrowKey.isPressed ? 1f : 0f)
              - (Keyboard.current.aKey.isPressed || Keyboard.current.leftArrowKey.isPressed ? 1f : 0f);
        braking = Keyboard.current.spaceKey.isPressed;
    }

    public void SetDriverActive(bool active)
    {
        playerDriving = active;
        if (!active) { throttle = 0f; steer = 0f; braking = false; }
    }
    public void SetDriveInput(float gas, float steering, bool brake)
    {
        throttle = Mathf.Clamp(gas, -1f, 1f);
        steer = Mathf.Clamp(steering, -1f, 1f);
        braking = brake;
    }
}
