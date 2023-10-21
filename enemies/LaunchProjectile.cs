using Godot;
using System;
using static System.Numerics.Complex;

public partial class LaunchProjectile : Node3D
{

	[Export] private PackedScene projectile_scene;
	
	public void LaunchProjectileAtTarget()
	{
		var projectile = projectile_scene.Instantiate() as RigidBody3D;
		projectile.GlobalPosition = GlobalPosition;
		GetTree().CurrentScene.AddChild(projectile);

		Node3D player = GetTree().GetFirstNodeInGroup("player") as Node3D;
		Vector3 t_pos = player.GlobalPosition;

		Vector3 pos = GlobalPosition;
		
		projectile.LinearVelocity = LaunchVelocity(t_pos, pos);
	}
	
	private Vector3 LaunchVelocity(Vector3 target, Vector3 position)
	{
		var gravity = 9.8f;
		var h = 3f;
		
		//LaunchData CalculateLaunchData() {
		float displacementY = target.Y - position.Y;
		Vector3 displacementXZ = new Vector3 (target.X - position.X, 0, target.Z - position.X);
		float time = Mathf.Sqrt(-2*h/gravity) + Mathf.Sqrt(2*(displacementY - h)/gravity);
		Vector3 velocityY = Vector3.Up * Mathf.Sqrt (-2 * gravity * h);
		Vector3 velocityXZ = displacementXZ / time;

		return velocityY + velocityXZ;
	}
	
}
