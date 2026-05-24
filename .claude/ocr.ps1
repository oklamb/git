Add-Type -AssemblyName System.Runtime.WindowsRuntime
Add-Type -AssemblyName System.Drawing

# Load image using System.Drawing (handles paths better)
$img = [System.Drawing.Image]::FromFile("c:\Users\易只扬\Documents\trae_projects\claude\.claude\spline.png")
$bmp = New-Object System.Drawing.Bitmap($img)
$w = $bmp.Width
$h = $bmp.Height

# Convert to a stream that WinRT can use
$ms = New-Object System.IO.MemoryStream
$bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Bmp)
$ms.Seek(0, [System.IO.SeekOrigin]::Begin)

# Create WinRT stream
$randomAccessStream = New-Object Windows.Storage.Streams.InMemoryRandomAccessStream
$outputStream = $randomAccessStream.GetOutputStreamAt(0)
$dataWriter = New-Object Windows.Storage.Streams.DataWriter($outputStream)

$buffer = New-Object byte[] (4096)
$bytesRead = $ms.Read($buffer, 0, $buffer.Length)
while ($bytesRead -gt 0) {
    $dataWriter.WriteBytes($buffer[0..($bytesRead-1)])
    $bytesRead = $ms.Read($buffer, 0, $buffer.Length)
}
$dataWriter.StoreAsync().AsTask().Wait()
$dataWriter.FlushAsync().AsTask().Wait()

# Decode bitmap
$decoderAsync = [Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync(
    [Windows.Graphics.Imaging.BitmapDecoder]::BmpDecoderId, $randomAccessStream
)
$decoder = $decoderAsync.AsTask().GetAwaiter().GetResult()

# Get SoftwareBitmap
$bitmapAsync = $decoder.GetSoftwareBitmapAsync()
$softwareBitmap = $bitmapAsync.AsTask().GetAwaiter().GetResult()

# OCR
$engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
$ocrAsync = $engine.RecognizeAsync($softwareBitmap)
$ocrResult = $ocrAsync.AsTask().GetAwaiter().GetResult()

Write-Host $ocrResult.Text

$bmp.Dispose()
$img.Dispose()
$ms.Dispose()
