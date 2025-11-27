// Run this script with: dart run tool/generate_icons.dart
// ignore_for_file: avoid_print

import 'dart:io';
import 'package:image/image.dart' as img;

void main() async {
  print('Generating VaultLock app icons from SVG design...');
  
  // Create a 1024x1024 icon matching your exact SVG design
  final image = img.Image(width: 1024, height: 1024);
  
  // Fill entire image with white first
  for (int y = 0; y < 1024; y++) {
    for (int x = 0; x < 1024; x++) {
      image.setPixelRgba(x, y, 255, 255, 255, 255);
    }
  }
  
  // Draw rounded square background (#F5F7FA)
  // SVG: <rect x="80" y="80" width="864" height="864" rx="180" fill="#F5F7FA"/>
  drawRoundedRect(image, 80, 80, 864, 864, 180, 245, 247, 250);
  
  // Draw the shield with gradient
  // SVG: transform="translate(220,180)" - shield path starts at this offset
  drawShieldFromSVG(image, 220, 180);
  
  // Save the main icon
  final iconDir = Directory('assets/icons');
  if (!iconDir.existsSync()) {
    iconDir.createSync(recursive: true);
  }
  
  File('assets/icons/app_icon.png').writeAsBytesSync(img.encodePng(image));
  print('Created: assets/icons/app_icon.png');
  
  // Generate Android mipmap icons
  final sizes = {
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192,
  };
  
  for (final entry in sizes.entries) {
    final resized = img.copyResize(image, width: entry.value, height: entry.value, interpolation: img.Interpolation.linear);
    final dir = Directory('android/app/src/main/res/mipmap-${entry.key}');
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    File('${dir.path}/ic_launcher.png').writeAsBytesSync(img.encodePng(resized));
    print('Created: mipmap-${entry.key}/ic_launcher.png');
  }
  
  print('Done! VaultLock app icons generated successfully.');
}

void drawRoundedRect(img.Image image, int rx, int ry, int width, int height, double radius, int r, int g, int b) {
  for (int y = ry; y < ry + height; y++) {
    for (int x = rx; x < rx + width; x++) {
      final localX = x - rx;
      final localY = y - ry;
      
      if (isInRoundedRect(localX, localY, width, height, radius)) {
        image.setPixelRgba(x, y, r, g, b, 255);
      }
    }
  }
}

bool isInRoundedRect(int x, int y, int width, int height, double radius) {
  if (x < 0 || x >= width || y < 0 || y >= height) return false;
  
  if (x < radius && y < radius) {
    return (x - radius) * (x - radius) + (y - radius) * (y - radius) <= radius * radius;
  }
  if (x >= width - radius && y < radius) {
    return (x - (width - radius)) * (x - (width - radius)) + (y - radius) * (y - radius) <= radius * radius;
  }
  if (x < radius && y >= height - radius) {
    return (x - radius) * (x - radius) + (y - (height - radius)) * (y - (height - radius)) <= radius * radius;
  }
  if (x >= width - radius && y >= height - radius) {
    return (x - (width - radius)) * (x - (width - radius)) + (y - (height - radius)) * (y - (height - radius)) <= radius * radius;
  }
  
  return true;
}

void drawShieldFromSVG(img.Image image, int offsetX, int offsetY) {
  final shieldWidth = 560 - 24;
  final shieldHeight = 680;
  final centerX = 292;
  
  for (int localY = 0; localY < shieldHeight; localY++) {
    double leftX, rightX;
    
    if (localY < 136) {
      final t = localY / 136.0;
      final widthAtY = 60 + (shieldWidth - 60) * t * t;
      leftX = centerX - widthAtY / 2;
      rightX = centerX + widthAtY / 2;
    } else if (localY < 356) {
      leftX = 24;
      rightX = 560;
    } else {
      final t = (localY - 356) / (680 - 356).toDouble();
      final halfWidth = (shieldWidth / 2) * (1 - t * t);
      leftX = centerX - halfWidth;
      rightX = centerX + halfWidth;
    }
    
    for (int localX = leftX.round(); localX < rightX.round(); localX++) {
      final absX = offsetX + localX;
      final absY = offsetY + localY;
      
      if (absX < 0 || absX >= image.width || absY < 0 || absY >= image.height) continue;
      
      final normX = (localX - 24) / shieldWidth.toDouble();
      final normY = localY / shieldHeight.toDouble();
      final gradientT = (normX * 0.8 + (normY - 0.2) / 0.6 * 0.8).clamp(0.0, 1.0);
      
      final r = (74 + (46 - 74) * gradientT).round().clamp(0, 255);
      final g = (91 + (226 - 91) * gradientT).round().clamp(0, 255);
      final b = (255 + (166 - 255) * gradientT).round().clamp(0, 255);
      
      image.setPixelRgba(absX, absY, r, g, b, 255);
    }
  }
  
  drawGlossOverlay(image, offsetX, offsetY);
}

void drawGlossOverlay(img.Image image, int offsetX, int offsetY) {
  final innerWidth = 504 - 80;
  final innerHeight = 604 - 40;
  final centerX = 292;
  final startY = 40;
  
  for (int localY = startY; localY < startY + innerHeight; localY++) {
    double leftX, rightX;
    final relY = localY - startY;
    
    if (relY < 104) {
      final t = relY / 104.0;
      final widthAtY = 80 + (innerWidth - 80) * t * t;
      leftX = centerX - widthAtY / 2;
      rightX = centerX + widthAtY / 2;
    } else if (relY < 300) {
      leftX = 80;
      rightX = 504;
    } else {
      final t = (relY - 300) / (innerHeight - 300).toDouble();
      final halfWidth = (innerWidth / 2) * (1 - t * t);
      leftX = centerX - halfWidth;
      rightX = centerX + halfWidth;
    }
    
    for (int localX = leftX.round(); localX < rightX.round(); localX++) {
      final absX = offsetX + localX;
      final absY = offsetY + localY;
      
      if (absX < 0 || absX >= image.width || absY < 0 || absY >= image.height) continue;
      
      final existing = image.getPixel(absX, absY);
      final er = existing.r.toInt();
      final eg = existing.g.toInt();
      final eb = existing.b.toInt();
      
      const opacity = 0.08;
      final nr = (er + (255 - er) * opacity).round().clamp(0, 255);
      final ng = (eg + (255 - eg) * opacity).round().clamp(0, 255);
      final nb = (eb + (255 - eb) * opacity).round().clamp(0, 255);
      
      image.setPixelRgba(absX, absY, nr, ng, nb, 255);
    }
  }
}
