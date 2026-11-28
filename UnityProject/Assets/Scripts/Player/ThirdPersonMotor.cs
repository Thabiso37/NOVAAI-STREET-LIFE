using UnityEngine;
using UnityEngine.InputSystem;

[RequireComponent(typeof(CharacterController))]
public sealed class ThirdPersonMotor : MonoBehaviour
{
    [Header("Movement")]
    [SerializeField] float walkSpeed = 3.2f;
    [SerializeField] float runSpeed = 5.8f;
    [SerializeField] float rotationSpeed = 12f;
    [SerializeField] float gravity = -22f;
    [SerializeField] float jumpHeight = 1.15f;
    [Header("References")]
    [SerializeField] Transform cameraTransform;

    CharacterController controller;
    Vector3 verticalVelocity;
    Vector2 mobileMove;
    bool mobileRun;
    bool mobileJump;

    void Awake()
    {
        controller = GetComponent<CharacterController>();
        if (cameraTransform == null && Camera.main != null)
            cameraTransform = Camera.main.transform;
    }

    void Update()
    {
        Vector2 input = ReadMoveInput();
        Vector3 forward = cameraTransform ? Vector3.ProjectOnPlane(cameraTransform.forward, Vector3.up).normalized : Vector3.forward;
        Vector3 right = cameraTransform ? Vector3.ProjectOnPlane(cameraTransform.right, Vector3.up).normalized : Vector3.right;
        Vector3 move = Vector3.ClampMagnitude(forward * input.y + right * input.x, 1f);

        bool running = mobileRun || (Keyboard.current != null && (Keyboard.current.leftShiftKey.isPressed || Keyboard.current.rightShiftKey.isPressed));
        float speed = running ? runSpeed : walkSpeed;

        if (move.sqrMagnitude > 0.01f)
        {
            Quaternion target = Quaternion.LookRotation(move, Vector3.up);
            transform.rotation = Quaternion.Slerp(transform.rotation, target, rotationSpeed * Time.deltaTime);
        }

        if (controller.isGrounded && verticalVelocity.y < 0f) verticalVelocity.y = -2f;
        bool jumpPressed = mobileJump || (Keyboard.current != null && Keyboard.current.spaceKey.wasPressedThisFrame);
        if (controller.isGrounded && jumpPressed)
            verticalVelocity.y = Mathf.Sqrt(jumpHeight * -2f * gravity);
        mobileJump = false;

        verticalVelocity.y += gravity * Time.deltaTime;
        controller.Move((move * speed + verticalVelocity) * Time.deltaTime);
    }

    Vector2 ReadMoveInput()
    {
        Vector2 value = mobileMove;
        if (Keyboard.current != null)
        {
            value.x += (Keyboard.current.dKey.isPressed || Keyboard.current.rightArrowKey.isPressed ? 1 : 0)
                     - (Keyboard.current.aKey.isPressed || Keyboard.current.leftArrowKey.isPressed ? 1 : 0);
            value.y += (Keyboard.current.wKey.isPressed || Keyboard.current.upArrowKey.isPressed ? 1 : 0)
                     - (Keyboard.current.sKey.isPressed || Keyboard.current.downArrowKey.isPressed ? 1 : 0);
        }
        return Vector2.ClampMagnitude(value, 1f);
    }

    // Connect these methods to on-screen joystick and buttons in the mobile UI.
    public void SetMove(Vector2 value) => mobileMove = Vector2.ClampMagnitude(value, 1f);
    public void SetRun(bool value) => mobileRun = value;
    public void PressJump() => mobileJump = true;
}
