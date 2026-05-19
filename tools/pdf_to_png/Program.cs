using Docnet.Core;
using Docnet.Core.Models;
using SixLabors.ImageSharp;
using SixLabors.ImageSharp.PixelFormats;

if (args.Length < 2)
{
    Console.Error.WriteLine("Usage: pdf_to_png <input.pdf> <output-directory> [scale]");
    return 1;
}

var inputPdf = Path.GetFullPath(args[0]);
var outputDirectory = Path.GetFullPath(args[1]);
var scale = args.Length >= 3 && double.TryParse(args[2], out var parsedScale)
    ? parsedScale
    : 3.0;

if (!File.Exists(inputPdf))
{
    Console.Error.WriteLine($"PDF not found: {inputPdf}");
    return 1;
}

Directory.CreateDirectory(outputDirectory);

using var docReader = DocLib.Instance.GetDocReader(inputPdf, new PageDimensions(scale));
var pageCount = docReader.GetPageCount();
var baseName = Path.GetFileNameWithoutExtension(inputPdf);

for (var pageIndex = 0; pageIndex < pageCount; pageIndex++)
{
    using var pageReader = docReader.GetPageReader(pageIndex);
    var width = pageReader.GetPageWidth();
    var height = pageReader.GetPageHeight();
    var bytes = pageReader.GetImage();
    using var image = Image.LoadPixelData<Bgra32>(bytes, width, height);
    var outputPath = Path.Combine(outputDirectory, $"{baseName}_page_{pageIndex + 1}.png");
    image.SaveAsPng(outputPath);
    Console.WriteLine(outputPath);
}

return 0;
