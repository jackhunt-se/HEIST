extends CharacterBody2D
class_name PlayerController

enum State { NORMAL, DASHING, SLIDING }

const PAN_SPEED = 100.0
const MAX_PAN_OFFSET = Vector2(160, 120)

var currentState = State.NORMAL
var isStateNew: bool = true

@onready var camera = $Camera2D
@onready var animated_sprite = $AnimatedSprite2D
@onready var collision_shape = $CollisionShape2D
@onready var capsule_shape = collision_shape.shape
@onready var left_outer = $RayCasts/Left_Outer
@onready var left_inner = $RayCasts/Left_Inner
@onready var right_inner = $RayCasts/Right_Inner
@onready var right_outer = $RayCasts/Right_Outer
@onready var ghost_scene = preload("res://scenes/ghost.tscn")

const GHOST_INTERVAL: float = 0.05 # 20 ghosts per second

var camera_pan_input = Vector2.ZERO
var camera_pan_offset = Vector2.ZERO
var ghost_timer: float = 0.0
var ghost_highlight_color: Color = Color.WHITE
var can_move: bool = true
var camera_offset_x: float = 80.0
var camera_offset_y: float = 40.0 
var y_smoothing: float = 2.0
var threshold = 10
var coyote_time_remaining: float = 0.0
var coyote_time: float = 0.15
var jump_buffer_time: float = 0.2
var jump_available: bool = true
var jump_buffer: bool = false
var can_dash: bool = true
var dash_buffered: bool = false
var slide_duration: float = 1.7
var slide_time_remaining: float
var slide_speed: float = 200.0 
var slide_exit_speed: float = 10.0
var boosted_jump_active: bool = false
var is_wall_sliding: bool = false
var wall_jump_pushback: float = 150.0
var normal_capsule_size = Vector2(6, 24)
var slide_capsule_size = Vector2(6, 12)
var was_sliding: bool = false
var wall_jump_disable_time: float = 0.3
var wall_cling_time_remaining: float = 0.0
var wall_cling_time: float = 0.1
var was_wall_sliding: bool = false
var perfect_dsj: bool = false
var perfect_dsj_color = Color(0.0, 0.9, 1.0)  # Bright blue
var pulse_time: float = 0.0

@export_group("Horizontal Movement")
@export var max_horizontal_speed: float
@export var horizontal_acceleration: float
@export var max_dash_speed: float
@export var min_dash_speed: float

@export_group("Jump and Fall")
@export var jump_height: float
@export var jump_time_to_peak: float
@export var jump_time_to_descent: float
@export var jump_cut_multiplier: float
@export var slide_jump_boost: float

@export_group("Wall Slide")
@export var max_wall_slide_speed: float

@onready var jump_velocity: float = (2.0 * jump_height) / jump_time_to_peak * -1.0
@onready var jump_gravity: float = (-2.0 * jump_height) / (jump_time_to_peak * jump_time_to_peak) * -1.0
@onready var fall_gravity: float = (-2.0 * jump_height) / (jump_time_to_descent * jump_time_to_descent) * -1.0
@onready var wall_gravity: float = ((-2.0 * jump_height) / (jump_time_to_descent * jump_time_to_descent) * -1.0) * 0.5

# Checkpoint handling
func _ready():
	if CheckpointManager.has_checkpoint:
		global_position = CheckpointManager.last_location
		# Instantly position camera to match
		camera.position_smoothing_enabled = false
		camera.reset_smoothing() 
		camera.force_update_scroll()
		# Re-enable smoothing next frame
		await get_tree().process_frame
		camera.position_smoothing_enabled = true


func _process(delta):
	match currentState:
		State.NORMAL:
			process_normal(delta)
		State.DASHING:
			process_dash(delta)
		State.SLIDING:
			process_slide(delta)
	isStateNew = false
	
	# Camera panning
	camera_pan_input = get_camera_pan_input()
	camera_pan_offset = camera_pan_offset.lerp(
	camera_pan_input * MAX_PAN_OFFSET, 
	PAN_SPEED * delta)
	
	update_camera(delta)
	
	# Perfectly timed DSJ VFX
	if abs(velocity.x) >= 250.0:
		ghost_timer -= delta
		if ghost_timer <= 0.0:
			spawn_ghost()
			ghost_timer = GHOST_INTERVAL
	else:
		ghost_timer = 0.0  # Reset if not moving fast
		
	pulse_time += delta * 5.0
	var pulse = 0.5 + 0.5 * sin(pulse_time)
	
	if perfect_dsj:
		highlight_ghosts((perfect_dsj_color) * (0.5 + 0.5 * pulse)) # Bright Blue and Pulsing
	else:
		highlight_ghosts(Color.WHITE)
	
	
func change_state(newState):
	currentState = newState
	isStateNew = true
	
	
func process_normal(delta):
	apply_gravity(delta)
	
	if was_sliding:
		# Reset Hitbox
		capsule_shape.height = normal_capsule_size.y
		capsule_shape.radius = normal_capsule_size.x 
		was_sliding = false # Reset Flag

	# Handle jump.
	if Input.is_action_just_pressed("jump"):
		if jump_available or is_wall_sliding or was_wall_sliding or coyote_time_remaining > 0:
			Jump()
		else:
			jump_buffer = true
			get_tree().create_timer(jump_buffer_time).timeout.connect(on_jump_buffer_timeout)
			
	# Cut jump if the button is released early
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= jump_cut_multiplier
	
	# Weird jump collision handling
	if right_outer.is_colliding() and !right_inner.is_colliding() \
		and !left_inner.is_colliding() and !left_outer.is_colliding():
			global_position.x -= 5
	if left_outer.is_colliding() and !left_inner.is_colliding() \
		and !right_inner.is_colliding() and !right_outer.is_colliding():
			global_position.x += 5

	# Movement handling (normal horizontal control)
	if can_move:
		var moveVector = Input.get_action_strength("right") - Input.get_action_strength("left")
		if moveVector == 0:
			velocity.x = lerp(0.0, velocity.x, pow(2, -50 * delta))
		
	# Clamp velocity at max horizontal speed normally
		if not boosted_jump_active:
			velocity.x += moveVector * horizontal_acceleration * delta
			velocity.x = clamp(velocity.x, -max_horizontal_speed, max_horizontal_speed)
		else:
			velocity.x += moveVector * delta
			if abs(velocity.x) > max_horizontal_speed && is_on_floor():
				velocity.x *= pow(0.9, 60 * delta)  # 10% deceleration per frame
		
		if abs(velocity.x) <= max_horizontal_speed + 0.5:
			boosted_jump_active = false  # Return to normal speed rules
			perfect_dsj = false # Reset

	# Handle Dash
	if Input.is_action_just_pressed("dash"):
		if is_on_floor() or can_dash:
			call_deferred("change_state", State.DASHING)
		else:
			dash_buffered = true # Store the dash input for later use
		
	# Handle buffered dash
	if is_on_floor():
		can_dash = true  # Reset dash when touching the ground
		if dash_buffered: # Use buffered dash
			dash_buffered = false
			call_deferred("change_state", State.DASHING)
			
	# Input direction and animation handling
	var direction = Input.get_axis("left", "right")
	
	 # Handle Slide
	if Input.is_action_just_pressed("slide") && is_on_floor():
		call_deferred("change_state", State.SLIDING)
	
	if direction > 0:
		animated_sprite.flip_h = false
	elif direction < 0:
		animated_sprite.flip_h = true

	
	if is_on_floor():
		if direction == 0:
			animated_sprite.play("idle")
		elif velocity.x < max_horizontal_speed:
			animated_sprite.play("walk")
		else:
			animated_sprite.play("run")
	if !is_on_floor():
		if is_wall_sliding:
			animated_sprite.play("wall_slide")
			if direction > 0:
				animated_sprite.flip_h = true
			elif direction < 0:
				animated_sprite.flip_h = false
			
		if velocity.y > 0 and !is_wall_sliding:
			animated_sprite.play("jump")
		if velocity.y < 0 and !is_wall_sliding:
			animated_sprite.play("fall")

	move_and_slide()
	

func process_dash(delta):
	if isStateNew:
		if not is_on_floor():
			can_dash = false  # Consume air dash
		
		# Dash logic continues here
		var moveVector = Input.get_action_strength("right") - Input.get_action_strength("left")
		var velocityMod = sign(moveVector) if moveVector != 0 else (-1 if animated_sprite.flip_h else 1)
			
		velocity = Vector2(max_dash_speed * velocityMod, 0.0)
	
	move_and_slide()

	# Stop horizontal movement if colliding with a wall
	if is_on_wall():
		velocity.x = 0
	
	velocity.x = lerp(0.0, velocity.x, pow(2, -8 * delta))
	
	# Transition to slide
	if Input.is_action_pressed("slide") && is_on_floor():
		call_deferred("change_state", State.SLIDING)
		return
	
	if abs(velocity.x) < min_dash_speed:
		call_deferred("change_state", State.NORMAL)


func process_slide(delta):
	if isStateNew:
		animated_sprite.play("slide")
		
		# Ensure minimum slide speed
		if abs(velocity.x) < slide_speed:
			velocity.x = slide_speed * sign(velocity.x)
			slide_time_remaining = slide_duration * 0.5
		else:
			slide_time_remaining = slide_duration  
			coyote_time = 0.25 # Increase length of coyote_time when sliding fast to make it more fair
			
		# Shrink Hitbox
		capsule_shape.height = slide_capsule_size.y
		capsule_shape.radius = slide_capsule_size.x 

	move_and_slide()
	
	# Apply Gravity
	apply_gravity(delta)

	# Decrement slide timer
	slide_time_remaining -= delta
	
	
	# Decelerate towards the last 20% of the slide by 10% a frame
	if slide_time_remaining < slide_duration * 0.2:
		velocity.x *= pow(0.9, 60 * delta)

	# Jumping out of slide
	if (Input.is_action_just_pressed("jump") and is_on_floor() and coyote_time_remaining == 0):
		Jump()
		
		# Preserve and boost horizontal velocity
		var boost_direction = sign(velocity.x) if velocity.x != 0 else 1
		velocity.x += slide_jump_boost * boost_direction  # ADD instead of enforce minimum
		
		# Set flag to ensure next state respects momentum
		boosted_jump_active = true
		was_sliding = true
		change_state(State.NORMAL)
		return
		
	if (Input.is_action_just_pressed("jump") and coyote_time_remaining > 0):
		Jump()
		
		# Preserve and boost horizontal velocity extra
		var boost_direction = sign(velocity.x) if velocity.x != 0 else 1
		velocity.x += slide_jump_boost * 200 * boost_direction # ADD instead of enforce minimum
		perfect_dsj = true
		
		# Set flag to ensure next state respects momentum
		boosted_jump_active = true
		was_sliding = true
		change_state(State.NORMAL)
		return
		
	# End slide if timer runs out OR slide button is released
	if slide_time_remaining <= 0 or !Input.is_action_pressed("slide"):
		was_sliding = true
		change_state(State.NORMAL)


func Jump():
	if not is_wall_sliding:
		velocity.y = jump_velocity
		jump_available = false
		coyote_time_remaining = 0
		coyote_time = 0.15 # Reset Coyote Time to regular value
	
	if is_wall_sliding and Input.is_action_pressed("right"): # Wall jump
		velocity.y = jump_velocity
		velocity.x = -wall_jump_pushback
		can_move = false
		can_dash = false
		await get_tree().create_timer(wall_jump_disable_time).timeout
		can_move = true
		can_dash = true
	elif is_wall_sliding and Input.is_action_pressed("left"): # Wall Jump
		velocity.y = jump_velocity
		velocity.x = wall_jump_pushback
		can_move = false
		can_dash = false
		await get_tree().create_timer(wall_jump_disable_time).timeout
		can_move = true
		can_dash = true


func get_player_gravity() -> float:
	if velocity.y < 0.0:
		return jump_gravity 
	elif is_wall_sliding:
		return wall_gravity
	else:
		return fall_gravity
	
	
func apply_gravity(delta):
	# Add the gravity for when the player is mid air
	if not is_on_floor() and !is_wall_sliding:
		if jump_available:
			if coyote_time_remaining <= 0.0: # Coyote timer stopped
				coyote_time_remaining = coyote_time # Enter Coyote Time
			
			coyote_time_remaining = max(0, coyote_time_remaining - delta)
				
		velocity.y += get_player_gravity() * delta
		velocity.y = min(velocity.y, 450.0)
		
	if coyote_time_remaining == 0:
		jump_available = false
	
	# Detect Wall Sliding
	if !is_on_floor() and is_on_wall():
		if Input.is_action_pressed("left") or Input.is_action_pressed("right"): # Moving into the wall
			if !was_wall_sliding:
				is_wall_sliding = true
				wall_cling_time_remaining = wall_cling_time # Start cling
		else: # No input but still against the wall
			is_wall_sliding = false
	else:
		is_wall_sliding = false
		
	# Add Wall Gravity (friction)
	if is_wall_sliding:
		if wall_cling_time_remaining > 0.0:
			wall_cling_time_remaining -= delta
			velocity.y = 15.0 # Cling - very slow vertical movement
		else:
			var target_speed = clamp(velocity.y + get_player_gravity() * delta, 0.0, max_wall_slide_speed)
			velocity.y = lerp(velocity.y, target_speed, delta * 10.0)
		can_dash = true

	# Update sliding tracker for the next frame
	was_wall_sliding = is_wall_sliding
		
	# Add No Gravity because the player is grounded
	if is_on_floor() and !is_wall_sliding:
		jump_available = true
		coyote_time_remaining = 0.0 # Reset Coyote Time when landing
		if jump_buffer:
			Jump() # Perform Buffered Jump
			jump_buffer = false


func on_jump_buffer_timeout():
	jump_buffer = false
	

func spawn_ghost():
	var ghost = ghost_scene.instantiate()
	ghost.global_position = global_position
	ghost.z_index = z_index - 1  # Appear behind the player

	var ghost_sprite = ghost.get_node("Sprite")
	ghost_sprite.texture = animated_sprite.sprite_frames.get_frame_texture(animated_sprite.animation, animated_sprite.frame)
	ghost_sprite.flip_h = animated_sprite.flip_h
	ghost_sprite.scale = animated_sprite.scale
	
	# Apply alternative colours
	ghost_sprite.modulate = ghost_highlight_color
	
	get_tree().current_scene.add_child(ghost)  # Add to the current scene
	

func highlight_ghosts(color: Color):
	ghost_highlight_color = color
	
	if perfect_dsj == false:
		ghost_highlight_color = Color.WHITE


func get_camera_pan_input() -> Vector2:
	var pan_input = Vector2.ZERO
	pan_input.x = Input.get_action_strength("look_right") - Input.get_action_strength("look_left")
	pan_input.y = Input.get_action_strength("look_down") - Input.get_action_strength("look_up")
	return pan_input

func update_camera(delta):
	var direction = Input.get_axis("left", "right")

	# --- Automatic offset based on player movement ---
	var player_offset_x = 0.0
	var player_offset_y = -camera.offset.y * 0.5  # Slight vertical smoothing

	if direction != 0:
		var player_center_offset = global_position.x - get_viewport_rect().size.x / 2
		if abs(player_center_offset) > threshold:
			player_offset_x = direction * camera_offset_x

	# --- Get right stick input for panning ---
	camera_pan_input = get_camera_pan_input()
	camera_pan_input = camera_pan_input.limit_length(1.0)

	# Lerp pan offset smoothly toward input * max offset
	camera_pan_offset = camera_pan_offset.lerp(
		camera_pan_input * MAX_PAN_OFFSET,
		PAN_SPEED * delta)

	# --- Final combined offset ---
	y_smoothing = 4.0
	var final_offset = Vector2.ZERO
	final_offset.x = lerp(camera.offset.x, player_offset_x + camera_pan_offset.x, 2 * delta)
	final_offset.y = lerp(camera.offset.y, player_offset_y + camera_pan_offset.y, y_smoothing * delta)

	camera.offset = final_offset



# Spring Functionality
func spring(power: float, direction:float) -> void:
	velocity.x = velocity.x - cos(direction) * power
	velocity.y = -sin(direction) * power
