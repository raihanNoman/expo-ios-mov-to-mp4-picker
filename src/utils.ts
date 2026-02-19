export function getFileSize(fileSizeInBytes: number) {
  const KB = 1024;
  const MB = KB * 1024;
  const GB = MB * 1024;

  return {
    toString(): string {
      if (fileSizeInBytes >= GB) {
        const sizeInGB = fileSizeInBytes / GB;
        return `${sizeInGB.toFixed(1)} GB`; // Keep 1 decimal place for GB
      } else if (fileSizeInBytes >= MB) {
        const sizeInMB = Math.round(fileSizeInBytes / MB);
        return `${sizeInMB} MB`; // Rounded number for MB
      } else if (fileSizeInBytes >= KB) {
        const sizeInKB = Math.round(fileSizeInBytes / KB);
        return `${sizeInKB} KB`; // Rounded number for KB
      } else {
        return `${fileSizeInBytes} Bytes`; // Bytes for sizes less than 1 KB
      }
    },
  };
}
