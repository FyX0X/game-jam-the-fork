import matplotlib.pyplot as plt
import re
import sys

def plot_gesture_from_tres(filepath):
    # 1. Read the Godot Resource file
    try:
        with open(filepath, 'r') as file:
            content = file.read()
    except FileNotFoundError:
        print(f"Error: File '{filepath}' not found.")
        return

    # 2. Extract the 'points' array using Regex
    # This looks for: points = Array[Vector3]([ ... ])
    points_match = re.search(r'points\s*=\s*Array\[Vector3\]\(\[(.*?)\]\)', content, re.DOTALL)
    if not points_match:
        print("Error: Could not find 'points' array in the file.")
        return

    points_str = points_match.group(1)
    
    # 3. Extract the X and Y coordinates
    # Matches Vector3(x, y, z) and captures x and y
    vectors = re.findall(r'Vector3\(([^,]+),\s*([^,]+),\s*[^)]+\)', points_str)
    
    if not vectors:
        print("Error: No points found inside the array.")
        return

    x_coords = [float(v[0]) for v in vectors]
    y_coords = [float(v[1]) for v in vectors]

    # 4. Extract gesture name for the title
    name_match = re.search(r'gesture_name\s*=\s*&?"([^"]+)"', content)
    gesture_name = name_match.group(1) if name_match else "Unknown Gesture"

    # 5. Plot the gesture
    plt.figure(figsize=(7, 7))
    
    # Draw the main line with markers
    plt.plot(x_coords, y_coords, marker='o', markersize=4, linestyle='-', color='#1f77b4', alpha=0.8)

    # Highlight Start and End points
    plt.plot(x_coords[0], y_coords[0], marker='s', color='green', markersize=8, label='Start')
    plt.plot(x_coords[-1], y_coords[-1], marker='X', color='red', markersize=8, label='End')

    # Godot's 2D canvas origin (0,0) is top-left, meaning Y goes down.
    # We invert the Y-axis so the shape looks exactly as drawn in-game.
    plt.gca().invert_yaxis()

    plt.title(f'Gesture Template: {gesture_name}')
    plt.xlabel('Normalized X')
    plt.ylabel('Normalized Y')
    plt.legend()
    plt.grid(True, linestyle='--', alpha=0.6)
    
    # Maintain equal aspect ratio to prevent stretching
    plt.axis('equal')
    
    plt.show()

if __name__ == "__main__":
    # Ensure a file path was passed as an argument, otherwise use default
    file_name = sys.argv[1] if len(sys.argv) > 1 else "Heal_5.tres"
    plot_gesture_from_tres(file_name)