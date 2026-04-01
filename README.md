# Bulk Upload Tool

A bash script for uploading multiple files to multiple FTP servers in parallel.

## Features

- **Bulk File Upload**: Upload files matching a pattern to remote FTP servers
- **Parallel Processing**: Upload to multiple FTP hosts simultaneously
- **Pattern Matching**: Use wildcards to match files (e.g., `*.zip`, `file*.txt`)
- **Logging**: All operations are logged to `upload.log`
- **Error Handling**: Detailed error messages for troubleshooting

## Prerequisites

- `bash` shell
- `lftp` command-line tool installed
  ```bash
  # Ubuntu/Debian
  sudo apt-get install lftp
  
  # macOS
  brew install lftp
  ```

## Setup

### 1. Create Environment Configuration

Create a `.env-credftp` file in the project directory with your FTP server credentials:

```bash
# .env-credftp
HOSTS=(
  "ftp.server1.com user1 password1"
  "ftp.server2.com user2 password2"
  "ftp.server3.com user3 password3"
)
```

**Important**: Keep this file secure and do not commit it to version control. Add to `.gitignore`:

```bash
echo ".env-credftp" >> .gitignore
```

### 2. Make Script Executable

```bash
chmod +x bulk-upload.sh
```

## Usage

### Basic Syntax

```bash
./bulk-upload.sh <FILE_PATTERN> <REMOTE_DIR>
```

### Parameters

- **FILE_PATTERN**: Pattern for files to upload (supports wildcards)
- **REMOTE_DIR**: Remote directory path on FTP server where files will be uploaded

### Examples

#### Upload a single file
```bash
./bulk-upload.sh file.zip /public_html/wp-content/themes
```

#### Upload all ZIP files
```bash
./bulk-upload.sh "*.zip" /public_html/wp-content/uploads
```

#### Upload multiple file types
```bash
./bulk-upload.sh "*.{zip,tar.gz}" /public_html/backup
```

#### Upload files with specific prefix
```bash
./bulk-upload.sh "backup_*.sql" /database/backups
```

## Output

The script logs all operations to `upload.log`:

```
===== START Thu Apr 1 10:30:45 UTC 2026 =====
[INFO] Files: file1.zip file2.zip
[INFO] Remote dir: /public_html/wp-content/uploads
[INFO] Uploading ke ftp.server1.com...
[SUCCESS] ftp.server1.com
[INFO] Uploading ke ftp.server2.com...
[SUCCESS] ftp.server2.com
===== DONE Thu Apr 1 10:30:52 UTC 2026 =====
```

## Troubleshooting

### No files matched the pattern
```
[ERROR] Tidak ada file yang cocok dengan pattern: *.zip
```
**Solution**: Ensure files exist and pattern is correct. Use `ls` to verify.

### .env-credftp file not found
```
[ERROR] File .env-credftp tidak ditemukan!
```
**Solution**: Create the `.env-credftp` file with proper credentials in the project directory.

### Upload failed (folder does not exist or permission issue)
```
[FAILED] hostname (kemungkinan folder tidak ada / permission issue)
```
**Solution**:
- Verify the remote directory exists on the FTP server
- Check FTP user has write permissions for the target directory
- Verify credentials are correct

### SSL Certificate Verification Issues
The script disables SSL certificate verification (`ssl:verify-certificate no`). If you need stricter security, modify the lftp command in the script.

## Configuration Tips

### For WordPress theme uploads:
```bash
./bulk-upload.sh "theme-*.zip" /public_html/wp-content/themes
```

### For WordPress plugin uploads:
```bash
./bulk-upload.sh "plugin-*.zip" /public_html/wp-content/plugins
```

### Upload files to any folder:
```bash
./bulk-upload.sh "*.tar.gz" /var/www/releases
./bulk-upload.sh "config_*.json" /etc/myapp
./bulk-upload.sh "data_*.csv" /shared/imports
```

## Security Notes

- **Protect credentials**: Never commit `.env-credftp` to version control
- **Use environment variables**: Consider using encrypted credential storage for production
- **Restrict file permissions**: `chmod 600 .env-credftp`
- **Monitor logs**: Regularly review `upload.log` for unauthorized access attempts

## Parallel Processing

The script uploads to all FTP hosts defined in `.env-credftp` simultaneously using background processes. The script waits for all uploads to complete before exiting.

To limit parallel processes, modify the script to add a counter before the `&` operator.
