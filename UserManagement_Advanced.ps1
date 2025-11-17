# ======================================================
# GLOBAL USER STORAGE
# ======================================================

if (-not $Global:Users) {
    $Global:Users = @()
}

# ======================================================
# NEW-USER  (Advanced ADD-USER)
# ======================================================
function New-User {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$Name,

        [Parameter(Mandatory)]
        [ValidateRange(1,120)]
        [int]$Age
    )

    # Already exists?
    if ($Global:Users.Name -contains $Name) {
        throw "User '$Name' already exists."
    }

    $user = [PSCustomObject]@{
        Name = $Name
        Age  = $Age
    }

    $Global:Users += $user

    Write-Verbose "Created user '$Name'."
    return $user
}

# ======================================================
# GET-USER  (Supports pipeline + wildcard + arrays)
# ======================================================
function Get-User {
    [CmdletBinding()]
    param(
        [Parameter(ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [string[]]$Name
    )

    process {
        if ($Name) {
            foreach ($n in $Name) {
                $Global:Users | Where-Object { $_.Name -like $n }
            }
        }
        else {
            $Global:Users
        }
    }
}

# ======================================================
# SET-USER  (Advanced UPDATE)
# Supports: pipeline objects OR -Name parameter
# ======================================================
function Set-User {
    [CmdletBinding()]
    param(
        [Parameter(ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [string]$Name,

        [Parameter()]
        [ValidateRange(1,120)]
        [int]$Age
    )

    process {
        # if it came from pipeline
        if ($_ -and $_.Name) {
            $Name = $_.Name
        }

        $user = $Global:Users | Where-Object { $_.Name -eq $Name }

        if (-not $user) {
            Write-Error "User '$Name' not found."
            return
        }

        Write-Verbose "Changing age for '$Name' from $($user.Age) to $Age."
        $user.Age = $Age

        return $user
    }
}

# ======================================================
# REMOVE-USER
# Supports -WhatIf / -Confirm / pipeline / multiple names
# ======================================================
function Remove-User {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(ValueFromPipeline, ValueFromPipelineByPropertyName)]
        [string[]]$Name
    )

    process {
        if ($_ -and $_.Name) {
            $Name = @($_.Name)
        }

        foreach ($n in $Name) {
            if ($PSCmdlet.ShouldProcess($n, "Remove user")) {
                $Global:Users = $Global:Users | Where-Object { $_.Name -ne $n }
                Write-Verbose "Removed user '$n'"
            }
        }
    }
}

# ======================================================
# EXPORT-USERS  → JSON
# ======================================================
function Export-Users {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Path
    )

    if (-not (Test-Path $Path)) {
        New-Item -ItemType File -Path $Path | Out-Null
    }

    $Global:Users | ConvertTo-Json -Depth 5 | Set-Content $Path

    Write-Verbose "Exported all users to '$Path'"
}

# ======================================================
# IMPORT-USERS  ← JSON (MERGE MODE)
# ======================================================
function Import-Users {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Path
    )

    if (-not (Test-Path $Path)) {
        throw "File '$Path' does not exist."
    }

    $importedUsers = Get-Content $Path | ConvertFrom-Json

    foreach ($user in $importedUsers) {
        if ($Global:Users.Name -contains $user.Name) {
            Write-Verbose "Skipping existing user '$($user.Name)'"
        }
        else {
            Write-Verbose "Importing user '$($user.Name)'"
            $Global:Users += $user
        }
    }
}
