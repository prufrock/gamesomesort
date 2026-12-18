//
//  GTransform.swift
//  gamesomesort
//
//  Created by David Kanenwisher on 6/17/25.
//

import VRTMath

/// The three basic parameters expected when transforming an entity in space.
///
/// Defaults to values that leave the entity unchanged (identity).
struct GEOTransform {
  var position: Float3 = [0, 0, 0]
  var quaternion: simd_quatf = float4x4.identity.q
  var scale: Float3 = [1, 1, 1]
}

/// This extension defines useful functions named to help understand the spaces
/// the GEOTransform is moving them between.
extension GEOTransform {
  /// Transforms a model from model space to world space, assuming the model
  /// is in model space. Technically, this transforms any entity from it's current
  /// space to a target space by applying all the current transformations.
  var modelMatrix: Float4x4 {
    let translation = Float4x4.translate(position)
    let rotation = Float4x4(quaternion)
    let scale = Float4x4.scale(scale)
    let modelMatrix = translation * rotation * scale
    return modelMatrix
  }
}

/// This extension defines math operations on GEOTransform.
extension GEOTransform {
  /// Concatenates two GEOTransforms.
  /// - Parameters:
  ///   - lhs: The transform treated as the destination space.
  ///   - rhs: The transform converted into the lhs's coordinate space.
  /// - Returns: The resulting GEOTransform.
  static func * (lhs: GEOTransform, rhs: GEOTransform) -> GEOTransform {
    // Scale the rhs position by the lhs scale and rotate it by the lhs's
    // quaternion to bring it into the lhs's space.
    let scaledPosition = lhs.scale * rhs.position
    let rotatedPosition = lhs.quaternion.act(scaledPosition)

    return GEOTransform(
      position: lhs.position + rotatedPosition,
      quaternion: lhs.quaternion * rhs.quaternion,
      scale: lhs.scale * rhs.scale,
    )
  }
}
