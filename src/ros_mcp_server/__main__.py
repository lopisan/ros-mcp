"""Entry point for the ROS MCP Server."""

import argparse
import sys


def main():
    """Main entry point for the ROS MCP Server."""
    parser = argparse.ArgumentParser(
        description="ROS1 Noetic MCP Server",
        formatter_class=argparse.ArgumentDefaultsHelpFormatter,
    )
    parser.add_argument(
        "--transport",
        choices=["stdio", "http", "sse"],
        default="stdio",
        help="Transport mode for MCP communication",
    )
    parser.add_argument(
        "--host",
        default="0.0.0.0",
        help="Host to bind HTTP server to",
    )
    parser.add_argument(
        "--port",
        type=int,
        default=8000,
        help="Port for HTTP server",
    )
    parser.add_argument(
        "--ros-node-name",
        default="mcp_ros_server",
        help="Name for the ROS node",
    )

    args = parser.parse_args()

    # Import here to avoid ROS import issues when just checking help
    from .server import mcp
    from .utils.ros_bridge import ROSBridge

    # Initialize ROS bridge with custom node name if provided
    bridge = ROSBridge()
    bridge.node_name = args.ros_node_name

    # Run the server with specified transport
    if args.transport == "stdio":
        mcp.run(transport="stdio")
    else:
        mcp.run(
            transport=args.transport,
            host=args.host,
            port=args.port,
        )


if __name__ == "__main__":
    main()
