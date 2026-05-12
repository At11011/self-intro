# Convert all PNG files in the current directory to JPGs
# while keeping output size under 500 kB.
#
# Requires ImageMagick:
# https://imagemagick.org

$maxFileSizeKB = 500
$maxFileSizeBytes = $maxFileSizeKB * 1024

# Initial quality settings
$startQuality = 90
$minQuality = 40
$qualityStep = 5

# Optional resizing
$resize = $true
$maxDimension = 1920

Get-ChildItem -Filter *.png | ForEach-Object {

    $inputFile = $_.FullName
    $outputFile = [System.IO.Path]::ChangeExtension($inputFile, ".jpg")

    Write-Host ""
    Write-Host "Processing $($_.Name)..."

    $quality = $startQuality
    $success = $false

    while ($quality -ge $minQuality) {

        # Remove previous output if it exists
        if (Test-Path $outputFile) {
            Remove-Item $outputFile
        }

        if ($resize) {
            magick $inputFile `
                -resize "${maxDimension}x${maxDimension}>" `
                -strip `
                -interlace Plane `
                -sampling-factor 4:2:0 `
                -quality $quality `
                $outputFile
        }
        else {
            magick $inputFile `
                -strip `
                -interlace Plane `
                -sampling-factor 4:2:0 `
                -quality $quality `
                $outputFile
        }

        if (-not (Test-Path $outputFile)) {
            Write-Host "Failed to create output file."
            break
        }

        $size = (Get-Item $outputFile).Length

        Write-Host ("  Quality {0} -> {1:N1} kB" -f $quality, ($size / 1KB))

        if ($size -le $maxFileSizeBytes) {
            $success = $true
            break
        }

        $quality -= $qualityStep
    }

    if ($success) {
        Write-Host "  SUCCESS: Final size = $([math]::Round($size / 1KB, 1)) kB"
    }
    else {
        Write-Host "  WARNING: Could not reduce below ${maxFileSizeKB} kB"
    }
}
