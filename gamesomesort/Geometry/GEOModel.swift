//
//  GEOModel.swift
//  gamesomesort
//
//  Created by David Kanenwisher on 7/15/25.
//

import MetalKit

/// Represents a 3D model for rendering.
///
/// Each model has a unique name and is only loaded once for a given set of
/// rendering parameters. Models are loaded once and reused when rendering
/// the entities assigned to them.
final class GEOModel: GEOUprightable {
  /// The transformation needed to bring the model into upright space.
  var upright = GEOTransform()
  /// The array of meshes allocated for the either from the loaded file or the primitive.
  var meshes: [GEOMesh] = []
  /// The filename of the model also used to identify it: unique, configures world entities.
  let name: String
  /// Whether to use instanced rendering for all instances of the model.
  let renderInstanced: Bool

  /// Create a new GEOModel instance by loading the model by name from the application bundle.
  /// - Parameters:
  ///   - name: The filename of the model also used to identify it: unique, configures world entities.
  ///   - controllerTexture: The texture controller to read textures from.
  ///   - device: The device used to load and render the model.
  ///   - upright: The transformation needed to bring the model into upright space.
  ///   - renderInstanced: Whether to use instanced rendering for all instances of the model.
  init(
    name: String,
    controllerTexture: ControllerTexture,
    device: MTLDevice,
    upright: GEOTransform,
    renderInstanced: Bool
  ) {
    guard let assertUrl = Bundle.main.url(forResource: name, withExtension: nil) else {
      fatalError("Model \(name) not found")
    }
    let allocator = MTKMeshBufferAllocator(device: device)
    let asset = MDLAsset(url: assertUrl, vertexDescriptor: .defaultLayout, bufferAllocator: allocator)
    asset.loadTextures()
    var mtkMeshes: [MTKMesh] = []
    let mdlMeshes = asset.childObjects(of: MDLMesh.self) as? [MDLMesh] ?? []
    mdlMeshes.forEach { mdlMesh in
      mdlMesh.addTangentBasis(
        forTextureCoordinateAttributeNamed: MDLVertexAttributeTextureCoordinate,
        tangentAttributeNamed: MDLVertexAttributeTangent,
        bitangentAttributeNamed: MDLVertexAttributeBitangent
      )
      mtkMeshes.append(
        try! MTKMesh(mesh: mdlMesh, device: device)
      )
    }
    meshes = zip(mdlMeshes, mtkMeshes).map {
      GEOMesh(mdlMesh: $0.0, mtkMesh: $0.1, controllerTexture: controllerTexture, device: device)
    }
    self.name = name
    self.upright = upright
    self.renderInstanced = renderInstanced
  }

  /// Creates a GEOModel of one of the primive types with it's rendering parameters.
  /// - Parameters:
  ///   - name: The name for the model: unique, configures world entities.
  ///   - primitiveType: One of the type supported by GEOPrimitive.
  ///   - controllerTexture: The texture source.
  ///   - device: The device targeted for rendering the model.
  ///   - upright: Describes how to transfrom the model into upright space.
  ///   - renderInstanced: Whether to use instanced rendering for all instances of the model.
  init(
    name: String,
    primitiveType: GEOPrimitive,
    controllerTexture: ControllerTexture,
    device: MTLDevice,
    upright: GEOTransform,
    renderInstanced: Bool
  ) {
    precondition(!name.isEmpty, "Name must not be empty")
    let mdlMesh = primitiveType.createMesh(device: device)
    mdlMesh.vertexDescriptor = MDLVertexDescriptor.defaultLayout
    mdlMesh.addTangentBasis(
      forTextureCoordinateAttributeNamed: MDLVertexAttributeTextureCoordinate,
      tangentAttributeNamed: MDLVertexAttributeTangent,
      bitangentAttributeNamed: MDLVertexAttributeBitangent
    )
    let mtkMesh = try! MTKMesh(mesh: mdlMesh, device: device)
    let mesh = GEOMesh(
      mdlMesh: mdlMesh,
      mtkMesh: mtkMesh,
      controllerTexture: controllerTexture,
      device: device
    )
    self.meshes = [mesh]
    self.name = name
    self.upright = upright
    self.renderInstanced = renderInstanced
  }
}

/// The primitive options for GEOModel.
///
/// The enums functions are defined in an extension to keep the options clear.
enum GEOPrimitive {
  case plane, sphere, icosahedron

  /// Creates a MDLMesh of one of the primitive types with extant 1.
  /// - Parameter device: The device the MDLMesh is allocated for.
  /// - Returns: A primitive MDLMesh.
  func createMesh(device: MTLDevice) -> MDLMesh {
    let allocator = MTKMeshBufferAllocator(device: device)
    switch self {
    case .icosahedron:
      return MDLMesh(
        icosahedronWithExtent: [1, 1, 1],
        inwardNormals: false,
        geometryType: .triangles,
        allocator: allocator
      )
    case .plane:
      return MDLMesh(
        planeWithExtent: [1, 1, 1],
        segments: [4, 4],
        geometryType: .triangles,
        allocator: allocator
      )
    case .sphere:
      return MDLMesh(
        sphereWithExtent: [1, 1, 1],
        segments: [30, 30],
        inwardNormals: false,
        geometryType: .triangles,
        allocator: allocator
      )
    }
  }
}
