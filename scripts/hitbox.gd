extends Area2D

func _on_body_entered(body: Node2D) -> void:
	# Ignore map boundary walls so touching them does not kill the player
	if body is StaticBody2D or body.is_in_group("walls"):
		return

	# Create death particles
	var particles = death_effect.instantiate()

	# Add Particles to the Current Scene
	get_tree().current_scene.add_child(particles)

	# Set the Particle Position
	particles.global_position = global_position

	# Start the death particles
	particles.emitting = true
	# Hide player
	hide()
	# Notify Main that the player was hit
	hit.emit()
	# Disable collision
	$CollisionShape2D.set_deferred("disabled", true)
