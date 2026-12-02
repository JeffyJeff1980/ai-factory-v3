Imports System
Imports System.Web.UI

Partial Public Class DefaultPage
    Inherits Page

    Protected Sub GreetButton_Click(sender As Object, e As EventArgs)
        Dim name As String = NameTextBox.Text.Trim()
        If String.IsNullOrWhiteSpace(name) Then
            ResultLabel.Text = "Please enter your name."
            Return
        End If
        ResultLabel.Text = "Hello, " & Server.HtmlEncode(name) & "!"
    End Sub
End Class
