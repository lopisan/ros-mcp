"""ROS1 Noetic MCP Server - Access ROS systems via Model Context Protocol."""

__version__ = "0.1.0"

from .server import mcp

__all__ = ["mcp", "__version__"]
