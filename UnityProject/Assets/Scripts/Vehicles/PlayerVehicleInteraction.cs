using UnityEngine;
using UnityEngine.InputSystem;

public sealed class PlayerVehicleInteraction : MonoBehaviour
{
    [SerializeField] float enterDistance = 3.2f;
    [SerializeField] Transform cameraTransform;
    [SerializeField] Transform exitPoint;
    [SerializeField] ThirdPersonMotor motor;
    [SerializeField] CharacterController characterController;
    ArcadeVehicleController currentVehicle;
    Transform previousParent;

    void Awake()
    {
        if (!motor) motor = GetComponent<ThirdPersonMotor>();
        if (!characterController) characterController = GetComponent<CharacterController>();
        if (!cameraTransform && Camera.main) cameraTransform = Camera.main.transform;
    }

    void Update()
    {
        if (Keyboard.current != null && Keyboard.current.eKey.wasPressedThisFrame)
            ToggleVehicle();
    }

    public void ToggleVehicle()
    {
        if (currentVehicle) ExitVehicle();
        else TryEnterVehicle();
    }

    void TryEnterVehicle()
    {
        Collider[] hits = Physics.OverlapSphere(transform.position, enterDistance);
        ArcadeVehicleController nearest = null;
        float best = float.MaxValue;
        foreach (Collider hit in hits)
        {
            var candidate = hit.GetComponentInParent<ArcadeVehicleController>();
            if (!candidate) continue;
            float distance = Vector3.Distance(transform.position, candidate.transform.position);
            if (distance < best) { best = distance; nearest = candidate; }
        }
        if (!nearest) return;

        currentVehicle = nearest;
        previousParent = transform.parent;
        if (characterController) characterController.enabled = false;
        if (motor) motor.enabled = false;
        transform.SetParent(currentVehicle.transform);
        transform.localPosition = new Vector3(0f, 0.85f, 0f);
        transform.localRotation = Quaternion.identity;
        currentVehicle.SetDriverActive(true);
    }

    void ExitVehicle()
    {
        currentVehicle.SetDriverActive(false);
        Transform vehicle = currentVehicle.transform;
        Vector3 position = exitPoint ? exitPoint.position : vehicle.position + vehicle.right * 1.8f;
        transform.SetParent(previousParent);
        transform.position = position;
        transform.rotation = Quaternion.Euler(0f, vehicle.eulerAngles.y, 0f);
        if (characterController) characterController.enabled = true;
        if (motor) motor.enabled = true;
        currentVehicle = null;
    }
}
