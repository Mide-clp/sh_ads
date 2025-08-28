// Main JavaScript for Analytics Dashboard

// Global variables
let currentQuery = '';
let isQueryRunning = false;

// Initialize the application
document.addEventListener('DOMContentLoaded', function() {
    initializeApp();
});

function initializeApp() {
    // Initialize tooltips
    initializeTooltips();
    
    // Initialize keyboard shortcuts
    initializeKeyboardShortcuts();
    
    // Initialize auto-save for query editor
    initializeQueryAutoSave();
    
    // Initialize table sorting
    initializeTableSorting();
    
    // Initialize responsive behavior
    initializeResponsiveBehavior();
}

// Initialize Bootstrap tooltips
function initializeTooltips() {
    const tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'));
    tooltipTriggerList.map(function (tooltipTriggerEl) {
        return new bootstrap.Tooltip(tooltipTriggerEl);
    });
}

// Initialize keyboard shortcuts
function initializeKeyboardShortcuts() {
    document.addEventListener('keydown', function(e) {
        // Ctrl+Enter to execute query (if on query page)
        if (e.ctrlKey && e.key === 'Enter') {
            const queryForm = document.querySelector('form[method="POST"]');
            if (queryForm) {
                e.preventDefault();
                executeQuery();
            }
        }
        
        // Ctrl+Shift+C to clear query
        if (e.ctrlKey && e.shiftKey && e.key === 'C') {
            e.preventDefault();
            clearQuery();
        }
        
        // Ctrl+S to save query (placeholder for future feature)
        if (e.ctrlKey && e.key === 's') {
            e.preventDefault();
            showNotification('Save feature coming soon!', 'info');
        }
    });
}

// Initialize query auto-save
function initializeQueryAutoSave() {
    const queryEditor = document.getElementById('sql_query');
    if (queryEditor) {
        // Load saved query from localStorage
        const savedQuery = localStorage.getItem('savedQuery');
        if (savedQuery && !queryEditor.value) {
            queryEditor.value = savedQuery;
        }
        
        // Auto-save query to localStorage
        queryEditor.addEventListener('input', function() {
            localStorage.setItem('savedQuery', this.value);
        });
    }
}

// Initialize table sorting
function initializeTableSorting() {
    const tables = document.querySelectorAll('.table-sortable');
    tables.forEach(table => {
        const headers = table.querySelectorAll('th[data-sortable]');
        headers.forEach(header => {
            header.addEventListener('click', function() {
                sortTable(table, this);
            });
            header.style.cursor = 'pointer';
            header.title = 'Click to sort';
        });
    });
}

// Sort table function
function sortTable(table, header) {
    const columnIndex = Array.from(header.parentElement.children).indexOf(header);
    const rows = Array.from(table.querySelectorAll('tbody tr'));
    const isAscending = header.classList.contains('sort-asc');
    
    // Remove existing sort classes
    table.querySelectorAll('th').forEach(th => {
        th.classList.remove('sort-asc', 'sort-desc');
    });
    
    // Sort rows
    rows.sort((a, b) => {
        const aValue = a.children[columnIndex].textContent.trim();
        const bValue = b.children[columnIndex].textContent.trim();
        
        // Try to parse as numbers
        const aNum = parseFloat(aValue.replace(/[$,%]/g, ''));
        const bNum = parseFloat(bValue.replace(/[$,%]/g, ''));
        
        if (!isNaN(aNum) && !isNaN(bNum)) {
            return isAscending ? bNum - aNum : aNum - bNum;
        } else {
            return isAscending ? bValue.localeCompare(aValue) : aValue.localeCompare(bValue);
        }
    });
    
    // Update table
    const tbody = table.querySelector('tbody');
    rows.forEach(row => tbody.appendChild(row));
    
    // Update header class
    header.classList.add(isAscending ? 'sort-desc' : 'sort-asc');
}

// Initialize responsive behavior
function initializeResponsiveBehavior() {
    // Handle mobile menu toggle
    const navbarToggler = document.querySelector('.navbar-toggler');
    const navbarCollapse = document.querySelector('.navbar-collapse');
    
    if (navbarToggler && navbarCollapse) {
        navbarToggler.addEventListener('click', function() {
            navbarCollapse.classList.toggle('show');
        });
    }
    
    // Handle window resize
    window.addEventListener('resize', function() {
        if (window.innerWidth > 768) {
            navbarCollapse.classList.remove('show');
        }
    });
}

// Execute query function
function executeQuery() {
    const queryEditor = document.getElementById('sql_query');
    if (!queryEditor || !queryEditor.value.trim()) {
        showNotification('Please enter a SQL query', 'warning');
        return;
    }
    
    if (isQueryRunning) {
        showNotification('Query is already running', 'info');
        return;
    }
    
    isQueryRunning = true;
    currentQuery = queryEditor.value.trim();
    
    // Show loading state
    const submitButton = document.querySelector('button[type="submit"]');
    const originalText = submitButton.innerHTML;
    submitButton.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Executing...';
    submitButton.disabled = true;
    
    // Submit form
    const form = queryEditor.closest('form');
    form.submit();
}

// Clear query function
function clearQuery() {
    const queryEditor = document.getElementById('sql_query');
    if (queryEditor) {
        queryEditor.value = '';
        localStorage.removeItem('savedQuery');
        showNotification('Query cleared', 'info');
    }
}

// Show notification function
function showNotification(message, type = 'info') {
    // Create notification element
    const notification = document.createElement('div');
    notification.className = `alert alert-${type} alert-dismissible fade show position-fixed`;
    notification.style.cssText = 'top: 20px; right: 20px; z-index: 9999; min-width: 300px;';
    notification.innerHTML = `
        ${message}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    `;
    
    // Add to page
    document.body.appendChild(notification);
    
    // Auto-remove after 5 seconds
    setTimeout(() => {
        if (notification.parentNode) {
            notification.remove();
        }
    }, 5000);
}

// Export table to CSV
function exportTableToCSV(tableId, filename = 'export.csv') {
    const table = document.getElementById(tableId);
    if (!table) return;
    
    const rows = table.querySelectorAll('tr');
    let csv = [];
    
    rows.forEach(row => {
        const cols = row.querySelectorAll('td, th');
        const rowData = [];
        cols.forEach(col => {
            rowData.push('"' + col.textContent.replace(/"/g, '""') + '"');
        });
        csv.push(rowData.join(','));
    });
    
    const csvContent = csv.join('\n');
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const link = document.createElement('a');
    
    if (link.download !== undefined) {
        const url = URL.createObjectURL(blob);
        link.setAttribute('href', url);
        link.setAttribute('download', filename);
        link.style.visibility = 'hidden';
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
    }
}

// Format numbers for display
function formatNumber(num, decimals = 2) {
    if (num === null || num === undefined) return '-';
    
    const numFloat = parseFloat(num);
    if (isNaN(numFloat)) return num;
    
    return numFloat.toLocaleString('en-US', {
        minimumFractionDigits: decimals,
        maximumFractionDigits: decimals
    });
}

// Format currency
function formatCurrency(amount, currency = 'USD') {
    if (amount === null || amount === undefined) return '-';
    
    const numFloat = parseFloat(amount);
    if (isNaN(numFloat)) return amount;
    
    return numFloat.toLocaleString('en-US', {
        style: 'currency',
        currency: currency
    });
}

// Format percentage
function formatPercentage(value, decimals = 1) {
    if (value === null || value === undefined) return '-';
    
    const numFloat = parseFloat(value);
    if (isNaN(numFloat)) return value;
    
    return numFloat.toLocaleString('en-US', {
        minimumFractionDigits: decimals,
        maximumFractionDigits: decimals
    }) + '%';
}

// Debounce function for performance
function debounce(func, wait, immediate) {
    let timeout;
    return function executedFunction(...args) {
        const later = () => {
            timeout = null;
            if (!immediate) func(...args);
        };
        const callNow = immediate && !timeout;
        clearTimeout(timeout);
        timeout = setTimeout(later, wait);
        if (callNow) func(...args);
    };
}

// Copy to clipboard function
function copyToClipboard(text) {
    if (navigator.clipboard && window.isSecureContext) {
        navigator.clipboard.writeText(text).then(() => {
            showNotification('Copied to clipboard!', 'success');
        }).catch(() => {
            fallbackCopyToClipboard(text);
        });
    } else {
        fallbackCopyToClipboard(text);
    }
}

// Fallback copy to clipboard
function fallbackCopyToClipboard(text) {
    const textArea = document.createElement('textarea');
    textArea.value = text;
    textArea.style.position = 'fixed';
    textArea.style.left = '-999999px';
    textArea.style.top = '-999999px';
    document.body.appendChild(textArea);
    textArea.focus();
    textArea.select();
    
    try {
        document.execCommand('copy');
        showNotification('Copied to clipboard!', 'success');
    } catch (err) {
        showNotification('Failed to copy to clipboard', 'error');
    }
    
    document.body.removeChild(textArea);
}

// Utility function to check if element is in viewport
function isInViewport(element) {
    const rect = element.getBoundingClientRect();
    return (
        rect.top >= 0 &&
        rect.left >= 0 &&
        rect.bottom <= (window.innerHeight || document.documentElement.clientHeight) &&
        rect.right <= (window.innerWidth || document.documentElement.clientWidth)
    );
}

// Lazy loading for tables
function initializeLazyLoading() {
    const tables = document.querySelectorAll('.table-lazy');
    const observer = new IntersectionObserver((entries) => {
        entries.forEach(entry => {
            if (entry.isIntersecting) {
                entry.target.classList.add('table-loaded');
                observer.unobserve(entry.target);
            }
        });
    });
    
    tables.forEach(table => observer.observe(table));
}

// Initialize lazy loading when DOM is ready
document.addEventListener('DOMContentLoaded', initializeLazyLoading);

// Export functions to global scope for use in templates
window.analyticsDashboard = {
    executeQuery,
    clearQuery,
    showNotification,
    exportTableToCSV,
    formatNumber,
    formatCurrency,
    formatPercentage,
    copyToClipboard,
    isInViewport
};
