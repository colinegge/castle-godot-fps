using Godot;
using System;

public partial class Pathfinding : Node3D
{
	[Export]
	public CharacterVelocity characterVelocity;

	public NavigationAgent3D agent;

	public override void _Ready()
	{
		base._Ready();
		agent = GetNode<NavigationAgent3D>("NavigationAgent3D");
		agent.VelocityComputed += OnVelocityComputed;
	}
	
	public void SetAvoidance(bool toggle)
	{
		agent.Use3DAvoidance = toggle;
	}

	public void SetTargetPosition(Vector3 targetPosition)
	{
		agent.TargetPosition = targetPosition;
	}
	
	public void FollowPath()
	{
		if (agent.IsTargetReached())
		{
			characterVelocity.Decelerate();
			return;
		}

		if (agent.IsTargetReachable())
		{
			Vector3 nextLocation = agent.GetNextPathPosition();
			Vector3 dir = GlobalPosition.DirectionTo(nextLocation);
			characterVelocity.AccelerateInDirection(dir);
			agent.Velocity = characterVelocity.Velocity;
		}

	}

	private void OnVelocityComputed(Vector3 velocity)
	{
		characterVelocity.Velocity = velocity;
	}

}
