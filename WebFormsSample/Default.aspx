<%@ Page Language="VB" AutoEventWireup="false" CodeBehind="Default.aspx.vb" Inherits="WebFormsSample.DefaultPage" %>
<!DOCTYPE html>
<html lang="en">
<head runat="server"><title>Web Forms Sample</title></head>
<body style="background-color: #CFE8FF;">
    <form id="MainForm" runat="server">
        <h1>Web Forms Sample</h1>
        <asp:Label ID="NameLabel" runat="server" AssociatedControlID="NameTextBox" Text="Your name:" />
        <asp:TextBox ID="NameTextBox" runat="server" MaxLength="100" />
        <asp:Button ID="GreetButton" runat="server" Text="Say hello" OnClick="GreetButton_Click" />
        <p><asp:Label ID="ResultLabel" runat="server" /></p>
    </form>
    <footer id="SiteFooter" style="margin-top: 2em; padding-top: 1em; border-top: 1px solid #595959; color: #333333;">
        <p>&copy; Web Forms Sample. All rights reserved.</p>
    </footer>
</body>
</html>
