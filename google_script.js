const SPREADSHEET_ID = "your_spreadsheet_id";
const SHEET_NAME = "your_sheet_name";
function createResponse(data) {
  const output = ContentService.createTextOutput(JSON.stringify(data));
  output.setMimeType(ContentService.MimeType.JSON);
  
  // Add CORS headers to prevent redirects
  output.setHeaders({
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type'
  });
  
  return output;
}
function ensureHeaders(sheet) {
  if (sheet.getLastRow() === 0) {
    const expectedHeaders = ['Created At', 'Name', 'Email', 'Phone', 'Status'];
    sheet.appendRow(expectedHeaders);
    return;
  }
  
  const headers = sheet.getRange(1, 1, 1, 5).getValues()[0];
  const expectedHeaders = ['Created At', 'Name', 'Email', 'Phone', 'Status'];
  
  // Check if headers match
  let headersMatch = true;
  for (let i = 0; i < expectedHeaders.length; i++) {
    if (headers[i] !== expectedHeaders[i]) {
      headersMatch = false;
      break;
    }
  }
  
  if (!headersMatch) {
    sheet.clear();
    sheet.appendRow(expectedHeaders);
  }
}

function getSheet() {
  try {
    const spreadsheet = SpreadsheetApp.openById(SPREADSHEET_ID);
    let sheet = spreadsheet.getSheetByName(SHEET_NAME);
    
    if (!sheet) {
      sheet = spreadsheet.insertSheet(SHEET_NAME);
    }
    
    return sheet;
  } catch (error) {
    throw new Error(`Unable to access spreadsheet: ${error.toString()}`);
  }
}

function doGet(e) {
  try {
    const sheet = getSheet();
    ensureHeaders(sheet);
    
    const lastRow = sheet.getLastRow();
    if (lastRow <= 1) {
      return createResponse([]);
    }
    
    const data = sheet.getRange(2, 1, lastRow - 1, 5).getValues();
    
    const users = data.map((row, index) => ({
      id: (index + 1).toString(),
      createdAt: row[0] ? new Date(row[0]).toISOString() : new Date().toISOString(),
      name: row[1] || '',
      email: row[2] || '',
      phone: row[3] || '',
      status: row[4] || 'Active'
    }));
    
    return createResponse(users);
  } catch(error) {
    console.error('Error in doGet:', error);
    return createResponse({
      success: false, 
      message: `Server error: ${error.toString()}`
    });
  }
}

function doPost(e) {
  try {
    if (!e.postData || !e.postData.contents) {
      throw new Error('No data provided');
    }
    
    const data = JSON.parse(e.postData.contents);
    const sheet = getSheet();
    ensureHeaders(sheet);
    
    switch(data.action) {
      case 'create':
        return createUser(sheet, data);
      case 'update':
        return updateUser(sheet, data);
      case 'delete':
        return deleteUser(sheet, data.id);
      default:
        return createResponse({
          success: false, 
          message: `Invalid action: ${data.action}`
        });
    }
  } catch(error) {
    console.error('Error in doPost:', error);
    return createResponse({
      success: false, 
      message: `Server error: ${error.toString()}`
    });
  }
}

function createUser(sheet, data) {
  try {
    const timestamp = new Date();
    
    sheet.appendRow([
      timestamp,
      data.name || '',
      data.email || '',
      data.phone || '',
      data.status || 'Active'
    ]);
    
    return createResponse({
      success: true, 
      message: 'User created successfully'
    });
  } catch(error) {
    throw new Error(`Failed to create user: ${error.toString()}`);
  }
}

function updateUser(sheet, data) {
  try {
    const userId = parseInt(data.id);
    const lastRow = sheet.getLastRow();
    
    if (userId < 1 || userId > (lastRow - 1)) {
      return createResponse({
        success: false, 
        message: 'User not found'
      });
    }
    
    const rowIndex = userId + 1; // +1 for header row
    
    // Update user data
    sheet.getRange(rowIndex, 2).setValue(data.name || '');
    sheet.getRange(rowIndex, 3).setValue(data.email || '');
    sheet.getRange(rowIndex, 4).setValue(data.phone || '');
    sheet.getRange(rowIndex, 5).setValue(data.status || 'Active');
    
    return createResponse({
      success: true, 
      message: 'User updated successfully'
    });
  } catch(error) {
    throw new Error(`Failed to update user: ${error.toString()}`);
  }
}

function deleteUser(sheet, userId) {
  try {
    const userIdInt = parseInt(userId);
    const lastRow = sheet.getLastRow();
    
    if (userIdInt < 1 || userIdInt > (lastRow - 1)) {
      return createResponse({
        success: false, 
        message: 'User not found'
      });
    }
    
    const rowIndex = userIdInt + 1; // +1 for header row
    sheet.deleteRow(rowIndex);
    
    return createResponse({
      success: true, 
      message: 'User deleted successfully'
    });
  } catch(error) {
    throw new Error(`Failed to delete user: ${error.toString()}`);
  }
}

function createResponse(data) {
  const output = ContentService.createTextOutput(JSON.stringify(data));
  output.setMimeType(ContentService.MimeType.JSON);
  
   return output;
}

 function testScript() {
  try {
    const sheet = getSheet();
    ensureHeaders(sheet);
    console.log('Script is working correctly!');
    return 'Success';
  } catch(error) {
    console.error('Test failed:', error);
    return `Error: ${error.toString()}`;
  }
}