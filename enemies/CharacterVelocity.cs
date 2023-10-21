using Godot;
using System;

public partial class CharacterVelocity : Node
{
	//settings
	[Export]
	public float maxSpeed = 10f;
	[Export]
	public float acceleration = 10f;	
	[Export]
	public float gravity = 30f;

	//status
	public Vector3 Velocity { get; set; }
	public Vector3? VelocityOverride { get; set; }


	public override void _Ready()
	{
		base._Ready();
		Velocity = Vector3.Zero;
	}

	/// <summary>
	/// Adds velocity instantly this frame
	/// </summary>
	/// <param name="velocity"></param>
	public void AddVelocity(Vector3 velocity)
	{
		Velocity += velocity;
	}

	public void AccelerateToVelocity(Vector3 velocity)
	{
		Velocity = Velocity.Lerp(velocity, acceleration * (float)GetPhysicsProcessDeltaTime());
	}

	public void Decelerate()
	{
		AccelerateToVelocity(Vector3.Zero);
	}
	
	public void AccelerateInDirection(Vector3 direction)
	{
		AccelerateToVelocity(direction * maxSpeed);
	}

	public void MaxVelocityInDirection(Vector3 direction)
	{
		Velocity = direction * maxSpeed;
	}
	
	public void MoveBody(CharacterBody3D body)
	{
		body.Velocity = VelocityOverride ?? Velocity;
		body.MoveAndSlide();
	}

}
