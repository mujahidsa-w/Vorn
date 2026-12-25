#!/usr/bin/env python3
"""Small, headless Blender MCP server for VORN.

Claude can create Blender scenes, run safe Python snippets inside Blender,
and export GLB files into the repository's assets/generated directory.
Run via Claude Code's project MCP configuration.
"""
from __future__ import annotations

import os
import subprocess
import tempfile
from pathlib import Path

from mcp.server.fastmcp import FastMCP

mcp = FastMCP("vorn-blender")
ROOT = Path(os.environ.get("VORN_PROJECT_ROOT", ".")).resolve()
BLENDER = os.environ.get("BLENDER_EXECUTABLE", "blender")
OUTPUT = ROOT / "assets" / "generated"
OUTPUT.mkdir(parents=True, exist_ok=True)


def run_blender(script: str, timeout: int = 180) -> str:
    with tempfile.NamedTemporaryFile("w", suffix=".py", encoding="utf-8", delete=False) as f:
        f.write(script)
        script_path = f.name
    try:
        result = subprocess.run(
            [BLENDER, "--background", "--factory-startup", "--python", script_path],
            cwd=ROOT,
            capture_output=True,
            text=True,
            timeout=timeout,
            check=False,
        )
        output = (result.stdout + "\n" + result.stderr).strip()
        if result.returncode != 0:
            raise RuntimeError(f"Blender exited with {result.returncode}:\n{output[-12000:]}")
        return output[-12000:] or "Blender completed successfully."
    finally:
        Path(script_path).unlink(missing_ok=True)


@mcp.tool()
def blender_version() -> str:
    """Return the installed Blender version."""
    result = subprocess.run([BLENDER, "--version"], capture_output=True, text=True, check=True)
    return result.stdout.splitlines()[0]


@mcp.tool()
def run_blender_python(code: str) -> str:
    """Run Python inside a fresh headless Blender scene. Use only project-safe operations."""
    return run_blender(code)


@mcp.tool()
def export_glb(code: str, filename: str) -> str:
    """Run Blender Python and export the resulting scene as GLB under assets/generated.

    filename must be a simple .glb filename, not a path.
    """
    name = Path(filename).name
    if not name.lower().endswith(".glb") or name in {".glb", "..glb"}:
        raise ValueError("filename must be a simple .glb filename")
    destination = (OUTPUT / name).resolve()
    if destination.parent != OUTPUT.resolve():
        raise ValueError("Invalid output path")
    script = code + "\n\nimport bpy\nbpy.ops.export_scene.gltf(filepath=" + repr(str(destination)) + ", export_format='GLB')\n"
    log = run_blender(script, timeout=300)
    if not destination.exists() or destination.stat().st_size == 0:
        raise RuntimeError("Blender finished but no GLB file was created.\n" + log)
    return f"Exported {destination.relative_to(ROOT)} ({destination.stat().st_size} bytes).\n{log}"


if __name__ == "__main__":
    mcp.run()
