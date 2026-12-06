import json
import os
import struct
import sys


def fail(message):
    print(f"ERROR: {message}", file=sys.stderr)
    raise SystemExit(2)


def main(path):
    if not os.path.isfile(path):
        fail(f"GLB file not found: {os.path.abspath(path)}")
    size = os.path.getsize(path)
    with open(path, "rb") as stream:
        header = stream.read(12)
        if len(header) != 12:
            fail("file is shorter than the 12-byte GLB header")
        magic, version, total_length = struct.unpack("<4sII", header)
        if magic != b"glTF" or version != 2:
            fail(f"expected GLB v2 header, got magic={magic!r}, version={version}")
        document = None
        remaining = total_length - 12
        while remaining >= 8:
            chunk_length, chunk_type = struct.unpack("<II", stream.read(8))
            chunk = stream.read(chunk_length)
            remaining -= 8 + chunk_length
            if len(chunk) != chunk_length:
                fail("truncated GLB chunk")
            if chunk_type == 0x4E4F534A:
                document = json.loads(chunk.rstrip(b"\x00 "))
        if document is None:
            fail("GLB contains no JSON chunk")

    accessors = document.get("accessors", [])
    meshes = document.get("meshes", [])
    nodes = document.get("nodes", [])
    scenes = document.get("scenes", [])
    parents = {}
    for parent_index, node in enumerate(nodes):
        for child_index in node.get("children", []):
            parents.setdefault(child_index, parent_index)

    def primitive_triangles(primitive):
        mode = primitive.get("mode", 4)
        if mode not in (4, 5, 6):
            return 0
        if "indices" in primitive:
            count = accessors[primitive["indices"]].get("count", 0)
        else:
            position_accessor = primitive.get("attributes", {}).get("POSITION")
            count = accessors[position_accessor].get("count", 0) if position_accessor is not None else 0
        if mode == 4:
            return count // 3
        return max(0, count - 2)

    mesh_triangles = [sum(primitive_triangles(p) for p in mesh.get("primitives", [])) for mesh in meshes]
    print(f"File: {os.path.abspath(path)}")
    print(f"File size: {size} bytes")
    print(f"GLB version: {version}")
    print(f"Materials: {len(document.get('materials', []))}")
    print(f"Textures: {len(document.get('textures', []))}")
    print(f"Images: {len(document.get('images', []))}")
    print(f"Meshes: {len(meshes)}")
    print(f"Nodes: {len(nodes)}")
    print(f"Total triangles: {sum(mesh_triangles)}")
    print("\nMesh triangle counts:")
    for index, mesh in enumerate(meshes):
        print(f"  mesh[{index}] {mesh.get('name') or '<unnamed>'}: {mesh_triangles[index]} triangles")

    def print_node(index, depth=0, seen=None):
        seen = set() if seen is None else seen
        indent = "  " * depth
        if index in seen:
            print(f"{indent}- [cycle to node {index}]")
            return
        seen.add(index)
        node = nodes[index]
        mesh_index = node.get("mesh")
        mesh_text = "none" if mesh_index is None else f"mesh[{mesh_index}] ({mesh_triangles[mesh_index]} triangles)"
        print(f"{indent}- node[{index}] {node.get('name') or '<unnamed>'}; mesh={mesh_text}")
        for child in node.get("children", []):
            print_node(child, depth + 1, seen.copy())

    roots = []
    if scenes:
        scene_index = document.get("scene", 0)
        if scene_index < len(scenes):
            roots = scenes[scene_index].get("nodes", [])
    if not roots:
        roots = [i for i in range(len(nodes)) if i not in parents]
    print("\nFull node tree:")
    for root_index in roots:
        print_node(root_index)

    referenced_images = set()
    for texture in document.get("textures", []):
        if "source" in texture:
            referenced_images.add(texture["source"])
    print("\nTexture/image resources:")
    for index, image in enumerate(document.get("images", [])):
        source = "embedded bufferView" if "bufferView" in image else image.get("uri", "<unspecified>")
        print(f"  image[{index}] {image.get('name') or '<unnamed>'}: {source}; referenced={index in referenced_images}")


if len(sys.argv) != 2:
    fail("usage: miata_glb_audit.py <model.glb>")
main(sys.argv[1])

