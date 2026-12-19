//
//  GEOMesh.swift
//  gamesomesort
//
//  Created by David Kanenwisher on 7/15/25.
//

import MetalKit

/// A mesh loaded from a model, loads of all it's submeshes.
///
/// Allocates MTLBuffers for the mesh's vertex buffers.
struct GEOMesh {
  // The vertex buffers used to render the mesh.
  var vertexBuffers: [MTLBuffer]
  // The submeshes that make up the mesh.
  var submeshes: [GEOSubmesh]

  /// Creates a GEOMesh by allocating it's vertex buffers and it's submeshes.
  /// - Parameters:
  ///   - mdlMesh: Holds the vertex information for the mesh.
  ///   - mtkMesh: Holds the texture information for the mesh.
  ///   - controllerTexture: The texture controller used by the submesh to load it's textures.
  ///   - device: The device to create buffers for.
  init(
    mdlMesh: MDLMesh,
    mtkMesh: MTKMesh,
    controllerTexture: ControllerTexture,
    device: MTLDevice
  ) {
    var vertexBuffers: [MTLBuffer] = []
    for mtkMeshBuffer in mtkMesh.vertexBuffers {
      vertexBuffers.append(mtkMeshBuffer.buffer)
    }
    self.vertexBuffers = vertexBuffers
    submeshes = zip(mdlMesh.submeshes!, mtkMesh.submeshes).map { mesh in
      GEOSubmesh(
        mdlSubmesh: mesh.0 as! MDLSubmesh,
        mtkSubmesh: mesh.1,
        textureController: controllerTexture,
        device: device
      )
    }
  }
}
