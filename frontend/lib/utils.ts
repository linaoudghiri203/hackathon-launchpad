/**
 * Format a date string to a readable format
 * @param dateString - ISO date string
 * @returns Formatted date string
 */
export const formatDate = (dateString: string): string => {
  return new Date(dateString).toLocaleString();
};

/**
 * Truncate a string to a maximum length
 * @param text - Text to truncate
 * @param maxLength - Maximum length
 * @returns Truncated text with ellipsis if needed
 */
export const truncate = (text: string, maxLength: number): string => {
  if (text.length <= maxLength) return text;
  return text.slice(0, maxLength) + '...';
};

/**
 * Validate if a string is a valid title
 * @param title - Title to validate
 * @returns True if valid, false otherwise
 */
export const isValidTitle = (title: string): boolean => {
  return title.trim().length > 0 && title.trim().length <= 255;
};
