using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;
using System.IO;

public class IconGenerator
{
    private static GraphicsPath CreateRoundedRectangle(RectangleF rect, float radius)
    {
        GraphicsPath path = new GraphicsPath();
        float diameter = radius * 2.0f;
        path.AddArc(rect.X, rect.Y, diameter, diameter, 180, 90);
        path.AddArc(rect.Right - diameter, rect.Y, diameter, diameter, 270, 90);
        path.AddArc(rect.Right - diameter, rect.Bottom - diameter, diameter, diameter, 0, 90);
        path.AddArc(rect.X, rect.Bottom - diameter, diameter, diameter, 90, 90);
        path.CloseFigure();
        return path;
    }

    public static void GenerateMasterIcon(string outputPath, string officialLogoPath)
    {
        int size = 1024;
        using (Bitmap bmp = new Bitmap(size, size, PixelFormat.Format32bppArgb))
        using (Graphics g = Graphics.FromImage(bmp))
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode = PixelOffsetMode.HighQuality;
            g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
            g.Clear(Color.Transparent);

            float pad = 36.0f;
            RectangleF bgRect = new RectangleF(pad, pad, size - (pad * 2.0f), size - (pad * 2.0f));
            float radius = 210.0f;

            using (GraphicsPath bgPath = CreateRoundedRectangle(bgRect, radius))
            {
                // Background Gradient: Rich Royal Indigo -> Deep Violet -> Purple
                using (LinearGradientBrush bgBrush = new LinearGradientBrush(
                    new PointF(pad, pad),
                    new PointF(size - pad, size - pad),
                    Color.FromArgb(255, 67, 56, 202),   // #4338CA
                    Color.FromArgb(255, 76, 29, 149)))  // #4C1D95
                {
                    ColorBlend blend = new ColorBlend();
                    blend.Colors = new Color[] {
                        Color.FromArgb(255, 67, 56, 202),   // Indigo 700
                        Color.FromArgb(255, 108, 92, 231),  // Violet Theme
                        Color.FromArgb(255, 124, 58, 237),  // Purple 600
                        Color.FromArgb(255, 59, 7, 100)     // Deep Royal
                    };
                    blend.Positions = new float[] { 0.0f, 0.35f, 0.70f, 1.0f };
                    bgBrush.InterpolationColors = blend;
                    g.FillPath(bgBrush, bgPath);
                }

                // Inner Border Stroke (subtle 3D glass edge)
                using (Pen borderPen = new Pen(Color.FromArgb(70, 255, 255, 255), 7.0f))
                {
                    g.DrawPath(borderPen, bgPath);
                }
            }

            // Top specular glow
            using (GraphicsPath glowPath = new GraphicsPath())
            {
                glowPath.AddEllipse(new RectangleF(80, 20, 864, 380));
                using (PathGradientBrush pgb = new PathGradientBrush(glowPath))
                {
                    pgb.CenterColor = Color.FromArgb(50, 255, 255, 255);
                    pgb.SurroundColors = new Color[] { Color.FromArgb(0, 255, 255, 255) };
                    g.FillPath(pgb, glowPath);
                }
            }

            // Draw Official Thanvibiz Logo Emblem in the upper-center
            if (File.Exists(officialLogoPath))
            {
                using (Image logoImg = Image.FromFile(officialLogoPath))
                {
                    // Luminous backdrop disc behind logo for extreme contrast and pop
                    float discSize = 520.0f;
                    float discX = (size - discSize) / 2.0f;
                    float discY = 120.0f;
                    RectangleF discRect = new RectangleF(discX, discY, discSize, discSize);

                    using (GraphicsPath discPath = new GraphicsPath())
                    {
                        discPath.AddEllipse(discRect);
                        using (PathGradientBrush pgb = new PathGradientBrush(discPath))
                        {
                            pgb.CenterColor = Color.FromArgb(100, 255, 255, 255);
                            pgb.SurroundColors = new Color[] { Color.FromArgb(0, 255, 255, 255) };
                            g.FillEllipse(pgb, discRect);
                        }
                    }

                    // Logo image with slight drop shadow
                    float logoSize = 490.0f;
                    float logoX = (size - logoSize) / 2.0f;
                    float logoY = 135.0f;

                    // Subtle shadow
                    RectangleF logoRect = new RectangleF(logoX, logoY, logoSize, logoSize);
                    g.DrawImage(logoImg, logoRect);
                }
            }

            // First Line: "THANVIBIZ" (Big, Bold, 64px)
            using (Font titleFont = new Font("Arial", 62, FontStyle.Bold, GraphicsUnit.Pixel))
            using (StringFormat sf = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center })
            {
                // Text drop shadow
                using (SolidBrush shadowBrush = new SolidBrush(Color.FromArgb(90, 0, 0, 0)))
                {
                    g.DrawString("THANVIBIZ", titleFont, shadowBrush, 514, 736, sf);
                }
                using (SolidBrush whiteBrush = new SolidBrush(Color.White))
                {
                    g.DrawString("THANVIBIZ", titleFont, whiteBrush, 512, 734, sf);
                }
            }

            // Second Line: "EMPLOYEE TRACKER" (Pill Badge)
            RectangleF subBadge = new RectangleF(220, 804, 584, 60);
            using (GraphicsPath subPath = CreateRoundedRectangle(subBadge, 30))
            {
                // Shadow
                using (SolidBrush shadowBrush = new SolidBrush(Color.FromArgb(70, 0, 0, 0)))
                {
                    RectangleF shadowRect = new RectangleF(subBadge.X, subBadge.Y + 3, subBadge.Width, subBadge.Height);
                    using (GraphicsPath sp = CreateRoundedRectangle(shadowRect, 30))
                    {
                        g.FillPath(shadowBrush, sp);
                    }
                }

                using (LinearGradientBrush subBrush = new LinearGradientBrush(
                    subBadge,
                    Color.FromArgb(255, 16, 185, 129), // Emerald
                    Color.FromArgb(255, 6, 182, 212),  // Cyan
                    LinearGradientMode.Horizontal))
                {
                    g.FillPath(subBrush, subPath);
                }

                using (Pen borderPen = new Pen(Color.FromArgb(120, 255, 255, 255), 2.0f))
                {
                    g.DrawPath(borderPen, subPath);
                }
            }

            using (Font subFont = new Font("Arial", 26, FontStyle.Bold, GraphicsUnit.Pixel))
            using (StringFormat sf = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center })
            using (SolidBrush whiteBrush = new SolidBrush(Color.White))
            {
                g.DrawString("EMPLOYEE TRACKER", subFont, whiteBrush, 512, 834, sf);
            }

            string dir = Path.GetDirectoryName(outputPath);
            if (!string.IsNullOrEmpty(dir) && !Directory.Exists(dir))
            {
                Directory.CreateDirectory(dir);
            }
            bmp.Save(outputPath, ImageFormat.Png);
        }
    }

    public static void GenerateHorizontalLogo(string outputPath, string officialLogoPath)
    {
        int width = 1200;
        int height = 360;
        using (Bitmap bmp = new Bitmap(width, height, PixelFormat.Format32bppArgb))
        using (Graphics g = Graphics.FromImage(bmp))
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode = PixelOffsetMode.HighQuality;
            g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
            g.Clear(Color.Transparent);

            // Left Emblem: Official Thanvibiz Logo
            float emblemSize = 260.0f;
            float pad = 48.0f;
            RectangleF emblemRect = new RectangleF(pad, (height - emblemSize) / 2.0f, emblemSize, emblemSize);

            if (File.Exists(officialLogoPath))
            {
                using (Image logoImg = Image.FromFile(officialLogoPath))
                {
                    g.DrawImage(logoImg, emblemRect);
                }
            }

            // Right Typography:
            // First Line: "Thanvibiz" (Big, Bold, 88px)
            float textX = pad + emblemSize + 36.0f;
            using (Font titleFont = new Font("Arial", 88, FontStyle.Bold, GraphicsUnit.Pixel))
            using (SolidBrush darkBrush = new SolidBrush(Color.FromArgb(255, 30, 41, 59)))
            using (StringFormat sf = new StringFormat { Alignment = StringAlignment.Near, LineAlignment = StringAlignment.Near })
            {
                g.DrawString("Thanvibiz", titleFont, darkBrush, textX, 68, sf);
            }

            // Second Line: "EMPLOYEE TRACKER" (Pill badge)
            RectangleF badgeRect = new RectangleF(textX, 196, 440, 60);
            using (GraphicsPath badgePath = CreateRoundedRectangle(badgeRect, 30))
            using (LinearGradientBrush badgeBrush = new LinearGradientBrush(
                badgeRect,
                Color.FromArgb(255, 108, 92, 231),
                Color.FromArgb(255, 6, 182, 212),
                LinearGradientMode.Horizontal))
            {
                g.FillPath(badgeBrush, badgePath);
            }

            using (Font subFont = new Font("Arial", 26, FontStyle.Bold, GraphicsUnit.Pixel))
            using (StringFormat sf = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center })
            using (SolidBrush whiteBrush = new SolidBrush(Color.White))
            {
                g.DrawString("EMPLOYEE TRACKER", subFont, whiteBrush, textX + 220, 226, sf);
            }

            string dir = Path.GetDirectoryName(outputPath);
            if (!string.IsNullOrEmpty(dir) && !Directory.Exists(dir))
            {
                Directory.CreateDirectory(dir);
            }
            bmp.Save(outputPath, ImageFormat.Png);
        }
    }

    public static void ResizeImage(string inputPath, string outputPath, int targetWidth, int targetHeight)
    {
        string dir = Path.GetDirectoryName(outputPath);
        if (!string.IsNullOrEmpty(dir) && !Directory.Exists(dir))
        {
            Directory.CreateDirectory(dir);
        }

        using (Image src = Image.FromFile(inputPath))
        using (Bitmap dst = new Bitmap(targetWidth, targetHeight, PixelFormat.Format32bppArgb))
        using (Graphics g = Graphics.FromImage(dst))
        {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
            g.PixelOffsetMode = PixelOffsetMode.HighQuality;
            g.Clear(Color.Transparent);
            g.DrawImage(src, new Rectangle(0, 0, targetWidth, targetHeight), 0, 0, src.Width, src.Height, GraphicsUnit.Pixel);
            dst.Save(outputPath, ImageFormat.Png);
        }
    }

    public static void CreateWindowsIco(string inputPath, string outputPath)
    {
        int[] sizes = new int[] { 16, 32, 48, 64, 128, 256 };
        byte[][] pngData = new byte[sizes.Length][];

        using (Image src = Image.FromFile(inputPath))
        {
            for (int i = 0; i < sizes.Length; i++)
            {
                int sz = sizes[i];
                using (Bitmap bmp = new Bitmap(sz, sz, PixelFormat.Format32bppArgb))
                using (Graphics g = Graphics.FromImage(bmp))
                using (MemoryStream ms = new MemoryStream())
                {
                    g.SmoothingMode = SmoothingMode.AntiAlias;
                    g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                    g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                    g.Clear(Color.Transparent);
                    g.DrawImage(src, 0, 0, sz, sz);
                    bmp.Save(ms, ImageFormat.Png);
                    pngData[i] = ms.ToArray();
                }
            }
        }

        using (FileStream fs = new FileStream(outputPath, FileMode.Create, FileAccess.Write))
        using (BinaryWriter bw = new BinaryWriter(fs))
        {
            bw.Write((ushort)0);
            bw.Write((ushort)1);
            bw.Write((ushort)sizes.Length);

            int offset = 6 + (16 * sizes.Length);

            for (int i = 0; i < sizes.Length; i++)
            {
                int sz = sizes[i];
                bw.Write((byte)(sz >= 256 ? 0 : sz));
                bw.Write((byte)(sz >= 256 ? 0 : sz));
                bw.Write((byte)0);
                bw.Write((byte)0);
                bw.Write((ushort)1);
                bw.Write((ushort)32);
                bw.Write((uint)pngData[i].Length);
                bw.Write((uint)offset);
                offset += pngData[i].Length;
            }

            for (int i = 0; i < sizes.Length; i++)
            {
                bw.Write(pngData[i]);
            }
        }
    }
}
