# Obtain Access Token for Encompass
$headers = New-Object "System.Collections.Generic.Dictionary[[String],[String]]"
$headers.Add("Content-Type", "application/x-www-form-urlencoded")

$body = "grant_type=password&username=dbayard%40encompass%3ABE901421&password=P%40s5w0rd&client_id=xi21h3z&client_secret=DFpEK5K%26DaEIhjzA0OyLzHb4xoUfImmL4OuIwth!qumn5tg65eSBvak7gf810hPW"

$response = Invoke-RestMethod 'https://api.elliemae.com/oauth2/v1/token' -Method 'POST' -Headers $headers -Body $body
$response | ConvertTo-Json
$etoken = $response.access_token

#Process CSV file
$conditionList = Import-Csv -Path "C:\Users\DavidBayard\Downloads\Enhanced Conditions Update.csv"
$conditionList | ForEach-Object {

#Process JSON file
# $jsonData = Get-Content -Path "C:\Users\DavidBayard\Downloads\Enhanced Conditions.json" | ConvertFrom-Json
# ForEach ($item in $jsonData) {
    $templateID = $_.id
    # $internalID = $item.internalId
    # $title = $item.title
    # $conditionType = $item.conditionType
    # $internalDesc = $item.internalDescription
    $externalDesc = $_.externalDescription
    # $category = $item.category
    # $source = $_.source
    # $recipient = $item.recipient
    # $priorTo = $item.priorTo
    
    #Write csv date to Encompass
    $headers1 = New-Object "System.Collections.Generic.Dictionary[[String],[String]]"
    $headers1.Add("Authorization", "Bearer $etoken")
    $headers1.Add("Content-Type", "application/json")

    $body1 = @"
    [
        {
            `"id`": `"$templateID`",
            `"externalDescription`": `"$externalDesc`",
            `"printDefinitions`": [
                `"InternalPrint`",
                `"ExternalPrint`"
            ]
        }
    ]
"@

    $result = Invoke-RestMethod 'https://api.elliemae.com/encompass/v3/settings/loan/conditions/templates?action=update&view=entity' -Method PATCH -Headers $headers1 -Body $body1
    $result | ConvertTo-Json
}

# Remove-Item -Path "C:\Users\DavidBayard\OneDrive - PRINCETON MORTGAGE CORPORATION\Documents\Wokring Code\Enhanced Conditions Request.csv"
