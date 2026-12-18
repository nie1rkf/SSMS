Public Shared Function StringToBarcode39String(ByVal value As String, Optional ByVal addChecksum As Boolean = False) As String
    ' Parameters : a string
    ' Return     : a string which give the bar code when it is dispayed with CODE128.TTF font
    '            : an empty string if the supplied parameter is no good
    Dim isValid As Boolean = True
    Dim currentChar As Char
    Dim returnValue As String = String.Empty
    Dim checksum As Integer = 0
    If value.Length > 0 Then
 
        'Check for valid characters
        For CharPos As Integer = 0 To value.Length - 1
            currentChar = Char.Parse(value.Substring(CharPos, 1))
            If Not ((currentChar >= "0"c AndAlso currentChar <= "9"c) OrElse (currentChar >= "A"c AndAlso currentChar <= "Z"c) OrElse currentChar = " "c OrElse currentChar = "-"c OrElse currentChar = "."c OrElse currentChar = "$"c OrElse currentChar = "/"c OrElse currentChar = "+"c OrElse currentChar = "%"c) Then
                isValid = False
                Exit For
            End If
        Next
        If isValid Then
            ' Add start char
            returnValue = "*"
            ' Add other chars, and calc checksum
            For CharPos As Integer = 0 To value.Length - 1
                currentChar = Char.Parse(value.Substring(CharPos, 1))
                returnValue += currentChar.ToString()
                If currentChar >= "0"c AndAlso currentChar <= "9"c Then
                    checksum = checksum + AscW(currentChar) - 48
                ElseIf currentChar >= "A"c AndAlso currentChar <= "Z"c Then
                    checksum = checksum + AscW(currentChar) - 55
                Else
                    Select Case currentChar
                        Case "-"c
                            checksum = checksum + AscW(currentChar) - 9
                            Exit Select
                        Case "."c
                            checksum = checksum + AscW(currentChar) - 9
                            Exit Select
                        Case "$"c
                            checksum = checksum + AscW(currentChar) + 3
                            Exit Select
                        Case "/"c
                            checksum = checksum + AscW(currentChar) - 7
                            Exit Select
                        Case "+"c
                            checksum = checksum + AscW(currentChar) - 2
                            Exit Select
                        Case "%"c
                            checksum = checksum + AscW(currentChar) + 5
                            Exit Select
                        Case " "c
                            checksum = checksum + AscW(currentChar) + 6
                            Exit Select
                    End Select
                End If
            Next
            ' Calculation of the checksum ASCII code
            If addChecksum Then
                checksum = checksum Mod 43
                If checksum >= 0 AndAlso checksum <= 9 Then
                    returnValue += (ChrW(checksum + 48)).ToString()
                ElseIf checksum >= 10 AndAlso checksum <= 35 Then
                    returnValue += (ChrW(checksum + 55)).ToString()
                Else
                    Select Case checksum
                        Case 36
                            returnValue += "-"
                            Exit Select
                        Case 37
                            returnValue += "."
                            Exit Select
                        Case 38
                            returnValue += " "
                            Exit Select
                        Case 39
                            returnValue += "$"
                            Exit Select
                        Case 40
                            returnValue += "/"
                            Exit Select
                        Case 41
                            returnValue += "+"
                            Exit Select
                        Case 42
                            returnValue += "%"
                            Exit Select
                    End Select
                End If
            End If
            ' Add stop char
            returnValue += "*"
        End If
    End If
    Return returnValue
End Function

Public Shared Function Code39(ByVal stringText As String) As Byte() 
	Dim result As Byte() = Nothing 
	Try result = GenerateImage("Code 3 de 9", StringToBarcode39String(stringText)) 
	Catch ex As Exception 
	End Try 
	Return result 
End Function

Public Shared Function GenerateImage(ByVal fontName As String, ByVal stringText As String) As Byte() 
	Dim oGraphics As System.Drawing.Graphics 
	Dim barcodeSize As System.Drawing.SizeF 
	Dim ms As System.IO.MemoryStream 

	Using font As New System.Drawing.Font(New System.Drawing.FontFamily("Free 3 of 9"), 36) 
	Using tmpBitmap As New System.Drawing.Bitmap(1, 1, System.Drawing.Imaging.PixelFormat.Format32bppArgb) 
	oGraphics = System.Drawing.Graphics.FromImage(tmpBitmap) 
	oGraphics.TextRenderingHint = System.Drawing.Text.TextRenderingHint.SingleBitPerPixel 
	barcodeSize = oGraphics.MeasureString(stringText, font) 
	oGraphics.Dispose() 
	End Using 

	Using newBitmap As New System.Drawing.Bitmap(barcodeSize.Width, barcodeSize.Height, System.Drawing.Imaging.PixelFormat.Format32bppArgb) 
	oGraphics = System.Drawing.Graphics.FromImage(newBitmap) 
	oGraphics.TextRenderingHint = System.Drawing.Text.TextRenderingHint.SingleBitPerPixel 
	Using oSolidBrushWhite As New System.Drawing.SolidBrush(System.Drawing.Color.White) 
	Using oSolidBrushBlack As New System.Drawing.SolidBrush(System.Drawing.Color.Black) 
	oGraphics.FillRectangle(oSolidBrushWhite, New System.Drawing.Rectangle(0, 0, barcodeSize.Width, barcodeSize.Height)) 
	oGraphics.DrawString(stringText, font, oSolidBrushBlack, 0, 0) 
	End Using 
	End Using 

	ms = New System.IO.MemoryStream() 
	newBitmap.Save(ms, System.Drawing.Imaging.ImageFormat.Png) 

	End Using 
	End Using 

	Return ms.ToArray() 
End Function
