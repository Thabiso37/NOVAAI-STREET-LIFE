using UnityEngine;

public sealed class FollowTargetMinimap : MonoBehaviour
{
    [SerializeField] Transform target;
    [SerializeField] float height = 45f;
    [SerializeField] bool rotateWithTarget = true;

    void LateUpdate()
    {
        if (!target) return;
        transform.position = target.position + Vector3.up * height;
        transform.rotation = rotateWithTarget
            ? Quaternion.Euler(90f, target.eulerAngles.y, 0f)
            : Quaternion.Euler(90f, 0f, 0f);
    }

    public void SetTarget(Transform value) => target = value;
}
