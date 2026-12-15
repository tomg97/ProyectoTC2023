# Exception Analysis: InvalidOperationException in FillUserComponents

## Problem Summary
**Exception**: `System.InvalidOperationException: "Invalid attempt to read when no data is present."`
**Location**: `DAL.Metodos.ManejaDbPerfil.FillUserComponents()` - Line 234
**User Affected**: "admin"

## Root Cause Analysis

The exception occurred when attempting to access columns from a `SqlDataReader` that were either:
1. **Missing from the query results** - The stored procedure didn't return all expected columns
2. **In an invalid state** - The reader state became corrupted during column access
3. **Column name mismatch** - The code expected columns that don't exist in the query

The original code accessed columns using the string indexer `reader["columnName"]`:
- Line 205: `reader["idPermiso"]`
- Line 206: `reader["nombre"]`
- Line 209-210: `reader["permiso"]`

### Call Stack Context
```
FillUserComponents (DAL) -> ManejaPermisos.FillUserComponents (BLL) 
  -> FormMain constructor (UI) -> LoginForm.btnLogin_Click
```

The error occurred during login when the application tried to load permissions for the "admin" user.

## Solution Implemented

Modified `DAL\Metodos\ManejaDbPerfil.cs` with the following improvements:

### 1. **Safe Column Access Pattern**
- Uses `GetOrdinal()` method to retrieve column indices before reading data
- Validates that all required columns exist before attempting to read rows
- Throws informative exception if columns are missing

### 2. **Column Existence Validation**
```csharp
int idPermisoOrdinal = GetOrdinal(reader, "idPermiso");
int nombreOrdinal = GetOrdinal(reader, "nombre");
int permisoOrdinal = GetOrdinal(reader, "permiso");

if (idPermisoOrdinal < 0 || nombreOrdinal < 0 || permisoOrdinal < 0) {
	throw new InvalidOperationException($"Stored procedure 'TraerPermisosByUsuario' did not return expected columns...");
}
```

### 3. **Using Statement for Reader**
- Wraps `SqlDataReader` in a `using` statement to ensure proper disposal
- Prevents resource leaks and reader state corruption

### 4. **Value Access via Ordinal**
- Uses `reader.GetValue(ordinal)` instead of `reader["columnName"]`
- More robust and faster than string-based column access
- Eliminates potential column name resolution issues

### 5. **Enhanced Error Context**
- Added try-catch around row processing with detailed error messages
- Includes username in error messages for debugging
- Original exception is re-thrown to preserve stack trace

### 6. **Helper Method**
```csharp
private int GetOrdinal(SqlDataReader reader, string columnName) {
	try {
		return reader.GetOrdinal(columnName);
	} catch {
		return -1;
	}
}
```
Safely retrieves column ordinal without throwing if column doesn't exist.

## Stored Procedure Verification

The stored procedure `TraerPermisosByUsuario` is defined as:
```sql
CREATE PROCEDURE [dbo].[TraerPermisosByUsuario]
	@nomUsu NVARCHAR(50)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT p.*
	FROM UsuarioPermiso up
	INNER JOIN Permisos p ON up.idPermiso = p.idPermiso
	WHERE up.nomUsu = @nomUsu;
END
```

**Expected Columns from Permisos table:**
- `idPermiso` (int) - Primary Key
- `nombre` (nvarchar(50))
- `permiso` (nvarchar(50), nullable)

## Recommended Follow-up Actions

1. **Verify Database Data**: Ensure the UsuarioPermiso table has an entry for user "admin"
   ```sql
   SELECT * FROM UsuarioPermiso WHERE nomUsu = 'admin'
   SELECT * FROM Permisos WHERE idPermiso IN (
	   SELECT idPermiso FROM UsuarioPermiso WHERE nomUsu = 'admin'
   )
   ```

2. **Test the Stored Procedure Directly**:
   ```sql
   EXEC TraerPermisosByUsuario @nomUsu = 'admin'
   ```

3. **Monitor the Enhanced Error Messages**: The new detailed error messages will help identify if:
   - The stored procedure returns no columns
   - Column names are misspelled
   - The user has no permissions assigned

## Changes Made
- **File**: `DAL\Metodos\ManejaDbPerfil.cs`
- **Method**: `FillUserComponents(Usuario u)` - Completely refactored for safety
- **New Helper**: `GetOrdinal(SqlDataReader reader, string columnName)` - Safely gets column ordinals
