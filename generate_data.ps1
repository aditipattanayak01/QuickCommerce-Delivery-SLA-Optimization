$outputPath = "d:\JOB\QuickCommerce_Delivery_Analysis\data\quick_commerce_orders.csv"

$locations = @(
    @{ Id = "DS_KOR01"; Name = "Koramangala" },
    @{ Id = "DS_IND02"; Name = "Indiranagar" },
    @{ Id = "DS_HSR03"; Name = "HSR Layout" },
    @{ Id = "DS_WHT04"; Name = "Whitefield" },
    @{ Id = "DS_JAY05"; Name = "Jayanagar" },
    @{ Id = "DS_BLR06"; Name = "Bellandur" }
)

$categories = @("Dairy & Breakfast", "Snacks & Munchies", "Fruits & Vegetables", "Instant & Frozen Food", "Beverages", "Home & Personal Care")
$paymentMethods = @("UPI", "Credit Card", "Debit Card", "Cash on Delivery")

$baseDate = [DateTime]::Parse("2024-03-01")
$totalDays = 90
$totalRows = 15000

$sb = [System.Text.StringBuilder]::new()
[void]$sb.AppendLine("order_id,customer_id,order_timestamp,store_id,store_location,category,order_value_inr,item_count,payment_method,order_status,prep_time_minutes,delivery_distance_km,traffic_condition,weather,transit_time_minutes,total_delivery_time_minutes,sla_target_minutes,is_sla_breached,delay_reason")

$rand = [System.Random]::new(101)

# Delete existing file if present
if (Test-Path $outputPath) { Remove-Item $outputPath -Force }

for ($i = 1; $i -le $totalRows; $i++) {
    $orderId = "ORD" + (10000 + $i)
    $custId = "CUST" + $rand.Next(1001, 4500)
    
    # Generate realistic operational hours: 7 AM to 11 PM (07:00 to 23:00)
    $dayOffset = $rand.Next(0, $totalDays)
    $hourRoll = $rand.Next(1, 101)
    if ($hourRoll -le 35) {
        $hour = $rand.Next(18, 23) # Peak evening rush: 6 PM to 11 PM (35%)
    } elseif ($hourRoll -le 60) {
        $hour = $rand.Next(7, 11)  # Morning breakfast rush: 7 AM to 11 AM (25%)
    } else {
        $hour = $rand.Next(11, 18) # Afternoon: 11 AM to 6 PM (40%)
    }
    $minute = $rand.Next(0, 60)
    $second = $rand.Next(0, 60)
    
    $currentDate = $baseDate.AddDays($dayOffset)
    $orderTime = [DateTime]::new($currentDate.Year, $currentDate.Month, $currentDate.Day, $hour, $minute, $second)
    $orderTimeStr = $orderTime.ToString("yyyy-MM-dd HH:mm:ss")
    
    $store = $locations[$rand.Next(0, $locations.Count)]
    $category = $categories[$rand.Next(0, $categories.Count)]
    $payMethod = $paymentMethods[$rand.Next(0, $paymentMethods.Count)]
    
    $itemCount = $rand.Next(1, 9)
    $orderValue = [Math]::Round(($itemCount * $rand.Next(80, 220)) + ($rand.NextDouble() * 50), 2)
    
    # Weather (Bengaluru monsoon simulation)
    $weatherRoll = $rand.Next(1, 101)
    if ($weatherRoll -le 65) { $weather = "Clear" }
    elseif ($weatherRoll -le 85) { $weather = "Cloudy" }
    elseif ($weatherRoll -le 95) { $weather = "Rainy" }
    else { $weather = "Heavy Rain" }
    
    # Traffic condition
    if ($hour -ge 18 -and $hour -le 21) {
        $trafficRoll = $rand.Next(1, 101)
        if ($trafficRoll -le 50) { $traffic = "High" }
        elseif ($trafficRoll -le 85) { $traffic = "Jam" }
        else { $traffic = "Moderate" }
    } else {
        $trafficRoll = $rand.Next(1, 101)
        if ($trafficRoll -le 55) { $traffic = "Low" }
        elseif ($trafficRoll -le 85) { $traffic = "Moderate" }
        else { $traffic = "High" }
    }
    
    # Prep time in dark store (Target is 3-4 mins)
    $prepTime = $rand.Next(3, 6)
    if ($hour -ge 19 -and $hour -le 21) {
        $prepTime += $rand.Next(2, 6) # Congestion surge
    }
    if ($itemCount -gt 5) {
        $prepTime += $rand.Next(1, 4)
    }
    
    # Distance in km (hyperlocal within 0.6 to 4.2 km)
    $distKm = [Math]::Round(($rand.NextDouble() * 3.4) + 0.6, 2)
    
    # Transit time
    $transit = [Math]::Round($distKm * 2.6)
    if ($traffic -eq "Moderate") { $transit += $rand.Next(1, 3) }
    elseif ($traffic -eq "High") { $transit += $rand.Next(3, 6) }
    elseif ($traffic -eq "Jam") { $transit += $rand.Next(6, 11) }
    
    if ($weather -eq "Rainy") { $transit += $rand.Next(2, 5) }
    elseif ($weather -eq "Heavy Rain") { $transit += $rand.Next(5, 9) }
    
    $transitTime = [int][Math]::Max(3, $transit)
    $totalTime = $prepTime + $transitTime
    $slaTarget = 15
    
    # Status
    $status = "Delivered"
    if ($totalTime -gt 24 -and $rand.Next(1, 101) -le 25) {
        $status = "Cancelled"
    }
    
    if ($totalTime -gt $slaTarget) {
        $isBreached = 1
        if ($weather -in @("Rainy", "Heavy Rain")) {
            $reason = "Severe Weather Disruption"
        } elseif ($prepTime -ge 7) {
            $reason = "Dark Store Packing Bottleneck"
        } elseif ($traffic -in @("High", "Jam")) {
            $reason = "Traffic Congestion"
        } else {
            $reason = "Rider Availability Lag"
        }
    } else {
        $isBreached = 0
        $reason = "On-Time Fulfillment"
    }
    
    $line = "$orderId,$custId,$orderTimeStr,$($store.Id),$($store.Name),$category,$orderValue,$itemCount,$payMethod,$status,$prepTime,$distKm,$traffic,$weather,$transitTime,$totalTime,$slaTarget,$isBreached,$reason"
    [void]$sb.AppendLine($line)
    
    if ($i % 2500 -eq 0) {
        [System.IO.File]::AppendAllText($outputPath, $sb.ToString())
        $sb.Clear()
    }
}

if ($sb.Length -gt 0) {
    [System.IO.File]::AppendAllText($outputPath, $sb.ToString())
    $sb.Clear()
}

Write-Output "Dataset re-generated successfully with realistic peak hours! Total rows: $totalRows"
