using UnityEngine;

public sealed class ThirdPersonCameraRig : MonoBehaviour
{
    [SerializeField] Transform target;
    [SerializeField] Vector3 offset = new Vector3(0f, 2.3f, -4.6f);
    [SerializeField] float followSharpness = 12f;
    [SerializeField] float lookHeight = 1.45f;

    void LateUpdate()
    {
        if (target == null) return;
        Vector3 desired = target.position + target.rotation * offset;
        float blend = 1f - Mathf.Exp(-followSharpness * Time.deltaTime);
        transform.position = Vector3.Lerp(transform.position, desired, blend);
        Vector3 lookPoint = target.position + Vector3.up * lookHeight;
        transform.rotation = Quaternion.Slerp(transform.rotation, Quaternion.LookRotation(lookPoint - transform.position), blend);
    }

    public void SetTarget(Transform value) => target = value;
}
