#!/usr/bin/env python3
"""
Generate Kawaii-style app icons for iOS
Creates icons in all required sizes with pastel gradient background
"""

from PIL import Image, ImageDraw, ImageFont
import os

# Icon sizes required for iOS
ICON_SIZES = [
    1024,  # App Store
    180, 120, 87, 80, 76, 60, 58, 40, 29, 20
]

def create_kawaii_icon(size):
    """Create a kawaii-style app icon with gradient background and checkmark"""
    # Create new image with transparency
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    # Create gradient background (pink to purple)
    for y in range(size):
        # Calculate color for this row (gradient from pink to purple)
        progress = y / size
        r = int(255 * (1 - progress * 0.2))  # Pink (255) to purple (204)
        g = int(204 * (1 - progress * 0.4))  # 204 to 122
        b = int(229 * (1 - progress * 0.1) + progress * 26)  # 229 to 255
        
        draw.rectangle([(0, y), (size, y + 1)], fill=(r, g, b, 255))
    
    # Draw rounded rectangle (app icon shape)
    corner_radius = int(size * 0.225)  # iOS standard corner radius
    mask = Image.new('L', (size, size), 0)
    mask_draw = ImageDraw.Draw(mask)
    mask_draw.rounded_rectangle([(0, 0), (size, size)], radius=corner_radius, fill=255)
    
    # Apply rounded corners
    output = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    output.paste(img, (0, 0), mask)
    
    # Draw white circle in center
    circle_size = int(size * 0.6)
    circle_pos = (size - circle_size) // 2
    draw_out = ImageDraw.Draw(output, 'RGBA')
    
    # Draw subtle shadow
    shadow_offset = int(size * 0.02)
    draw_out.ellipse(
        [(circle_pos + shadow_offset, circle_pos + shadow_offset), 
         (circle_pos + circle_size + shadow_offset, circle_pos + circle_size + shadow_offset)],
        fill=(0, 0, 0, 30)
    )
    
    # Draw white circle
    draw_out.ellipse(
        [(circle_pos, circle_pos), (circle_pos + circle_size, circle_pos + circle_size)],
        fill=(255, 255, 255, 230)
    )
    
    # Draw checkmark
    checkmark_size = int(size * 0.35)
    checkmark_x = size // 2 - checkmark_size // 2
    checkmark_y = size // 2 - checkmark_size // 2
    
    # Checkmark path (simplified)
    line_width = max(int(size * 0.08), 2)
    
    # Short line of checkmark
    draw_out.line(
        [(checkmark_x + checkmark_size * 0.2, checkmark_y + checkmark_size * 0.5),
         (checkmark_x + checkmark_size * 0.45, checkmark_y + checkmark_size * 0.75)],
        fill=(255, 105, 180, 255),  # Pink
        width=line_width
    )
    
    # Long line of checkmark
    draw_out.line(
        [(checkmark_x + checkmark_size * 0.45, checkmark_y + checkmark_size * 0.75),
         (checkmark_x + checkmark_size * 0.85, checkmark_y + checkmark_size * 0.25)],
        fill=(147, 112, 219, 255),  # Purple
        width=line_width
    )
    
    return output

def main():
    """Generate all icon sizes"""
    output_dir = "KawaiReminders/Assets.xcassets/AppIcon.appiconset"
    
    print("🎀 Generating Kawaii app icons...")
    
    for size in ICON_SIZES:
        print(f"  Creating {size}x{size} icon...")
        icon = create_kawaii_icon(size)
        
        # Save icon
        filename = f"icon-{size}.png"
        filepath = os.path.join(output_dir, filename)
        icon.save(filepath, 'PNG')
    
    # Also create @2x and @3x versions
    for base_size in [20, 29, 40, 60, 76]:
        for scale in [2, 3]:
            actual_size = base_size * scale
            if actual_size <= 180:  # Don't duplicate if already created
                print(f"  Creating {base_size}x{base_size}@{scale}x icon...")
                icon = create_kawaii_icon(actual_size)
                filename = f"icon-{base_size}@{scale}x.png"
                filepath = os.path.join(output_dir, filename)
                icon.save(filepath, 'PNG')
    
    print("✨ Icons generated successfully!")
    print(f"📁 Saved to: {output_dir}")

if __name__ == "__main__":
    main()
