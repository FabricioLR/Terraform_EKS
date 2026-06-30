<?php
session_start();
$uploadDir = '/var/www/html/uploads/';

if (!file_exists($uploadDir)) {
    mkdir($uploadDir, 0777, true);
}

if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_FILES['uploaded_file'])) {
    $_SESSION["message"] = "";
    $file = $_FILES['uploaded_file'];
    $targetFile = $uploadDir . basename($file['name']);
    
    if (move_uploaded_file($file['tmp_name'], $targetFile)) {
        $_SESSION["message"] = "<p style='color: green;'>File uploaded successfully!</p>";
    } else {
        $_SESSION["message"] = "<p style='color: red;'>Error uploading file.</p>";
    }
    header("Location: index.php");
    exit();
}

$files = array_diff(scandir($uploadDir), array('.', '..'));
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <title>Client Shared Storage App</title>
</head>
<body>
    <h1>Client Shared Storage - <?php echo gethostname(); ?></h1>
    <?php if (isset($_SESSION["message"])){ echo $_SESSION["message"]; }?>

    <h3>Upload New File</h3>
    <form action="" method="POST" enctype="multipart/form-data">
        <input type="file" name="uploaded_file" required>
        <button type="submit">Upload</button>
    </form>

    <h3>Uploaded Files:</h3>
    <ul>
        <?php if (empty($files)): ?>
            <li>No files uploaded yet.</li>
        <?php else: ?>
            <?php foreach ($files as $file): ?>
                <li><?php echo htmlspecialchars($file); ?></li>
            <?php endforeach; ?>
        <?php endif; ?>
    </ul>
</body>
</html>