# Global liste med brugere
$Global:Users = @()

function Add-User {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position=0)]
        [string]$Name,

        [Parameter(Mandatory, Position=1)]
        [int]$Age
    )

    $user = [PSCustomObject]@{
        Name = $Name
        Age  = $Age
    }

    $Global:Users += $user
    return $user
}

function Get-Users {
    [CmdletBinding()]
    param(
        [string]$Name
    )

    if ($PSBoundParameters.ContainsKey('Name')) {
        $Global:Users | Where-Object { $_.Name -eq $Name }
    }
    else {
        $Global:Users
    }
}

function Update-Users {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Name,

        [Parameter(Mandatory)]
        [int]$Age
    )

    $user = $Global:Users | Where-Object { $_.Name -eq $Name }

    if ($null -ne $user) {
        $user.Age = $Age
        return $user
    }
    else {
        Write-Warning "User '$Name' not found."
    }
}

function Remove-User {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Name
    )

    $Global:Users = $Global:Users | Where-Object { $_.Name -ne $Name }
}
# Global liste med brugere
$Global:Users = @()

function Add-User {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position=0)]
        [string]$Name,

        [Parameter(Mandatory, Position=1)]
        [int]$Age
    )

    $user = [PSCustomObject]@{
        Name = $Name
        Age  = $Age
    }

    $Global:Users += $user
    return $user
}

function Get-Users {
    [CmdletBinding()]
    param(
        [string]$Name
    )

    if ($PSBoundParameters.ContainsKey('Name')) {
        $Global:Users | Where-Object { $_.Name -eq $Name }
    }
    else {
        $Global:Users
    }
}

function Update-Users {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Name,

        [Parameter(Mandatory)]
        [int]$Age
    )

    $user = $Global:Users | Where-Object { $_.Name -eq $Name }

    if ($null -ne $user) {
        $user.Age = $Age
        return $user
    }
    else {
        Write-Warning "User '$Name' not found."
    }
}

function Remove-User {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Name
    )

    $Global:Users = $Global:Users | Where-Object { $_.Name -ne $Name }
}