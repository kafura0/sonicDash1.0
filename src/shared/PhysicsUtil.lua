local PhysicsUtil = {}

-- Project a vector onto a plane defined by a normal
function PhysicsUtil.ProjectOnPlane(vector: Vector3, planeNormal: Vector3): Vector3
	local component = vector:Dot(planeNormal)
	return vector - (planeNormal * component)
end

-- Get the slope angle in degrees from a normal vector (Assuming Y is up)
function PhysicsUtil.GetSlopeAngle(normal: Vector3): number
	local dot = normal:Dot(Vector3.yAxis)
	local angleRad = math.acos(math.clamp(dot, -1, 1))
	return math.deg(angleRad)
end

-- Calculate acceleration vector based on slope
function PhysicsUtil.GetSlopeAcceleration(normal: Vector3, gravityStrength: number): Vector3
	-- Simplified: Down the slope
	-- Gravity points down (-Y). 
	-- Slope tangent is what we want.
	local downVector = -Vector3.yAxis
	local slopeTangent = PhysicsUtil.ProjectOnPlane(downVector, normal).Unit
	return slopeTangent * gravityStrength * (1 - math.abs(normal.Y)) -- More steep = more speed
end

return PhysicsUtil
