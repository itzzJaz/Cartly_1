//
//  ContentView.swift
//  Cartly
//
//  Created by Jazlaan Jamsheer on 23/03/2026.
//

import SwiftUI

struct Expenses:Identifiable{
    var id = UUID()
    var amt:String
    var date:String
    var shop:String
}

struct ContentView: View {
    @State var name = "Guest"
    @State var weekly_bud = 600
    @State var total_week_spent:Int = 0
    @State var total_month_spent:Int = 0
    @State var monthly_bud = 2400
    @State var expenses:[Expenses] = [Expenses(amt:"200", date:"23/3/26", shop: "Nesto")]
    
    var body: some View {
        TabView{
            HomeView( name:$name ,weekly_bud: $weekly_bud, total_week_spent: $total_week_spent, total_month_spent: $total_month_spent,monthly_bud: $monthly_bud,expenses: $expenses).tabItem{(Image(systemName: "house"))}
            AddView(weekly_bud: $weekly_bud, total_week_spent: $total_week_spent, total_month_spent: $total_month_spent, monthly_bud: $monthly_bud, expenses: $expenses)
                .tabItem{(Image(systemName: "plus"))}
            ExpView(weekly_bud: $weekly_bud, total_week_spent: $total_week_spent, total_month_spent: $total_month_spent, monthly_bud: $monthly_bud, expenses: $expenses)
                .tabItem{(Image(systemName: "wallet.bifold.fill"))}
        }
    }
}

struct HomeView : View {
    @Binding var name:String
    @Binding var weekly_bud:Int
    @Binding var total_week_spent:Int
    @Binding var total_month_spent:Int
    @Binding var monthly_bud:Int
    @Binding var expenses:[Expenses]
        
    var body: some View {
        
            
        ZStack{
            Color.yellow.opacity(0.35).ignoresSafeArea()
            ScrollView{
                
                VStack(spacing:20){
                    Text("Hello \(name)").font(.largeTitle)
                    let w_left = weekly_bud - Int(total_week_spent)
                    let m_left = monthly_bud - Int(total_month_spent)
                    Text("Monthly Budget Left : \(m_left)")
                    Text("Weekly Budget Left: \(w_left)")
                    
                    
                }.padding().font(.title2)
                
            }
            }
        }
        
    }
struct AddView : View{
    @Binding var weekly_bud:Int
    @Binding var total_week_spent:Int
    @Binding var total_month_spent:Int
    @Binding var monthly_bud:Int
    @Binding var expenses:[Expenses]
    @State var amt = ""
    @State var date = ""
    @State var name = ""
    @State private var editingExpense: Expenses? = nil
    @State private var editAmt: String = ""
    @State private var editDate: String = ""
    @State private var editName: String = ""
    var body: some View{
        
        ZStack{
            Color.yellow.opacity(0.35).ignoresSafeArea()
            VStack{
                Text("ADD EXPENSE").font(.largeTitle).bold()
                
                HStack{
                    
                    TextField("Amount", text:$amt ).bold()

                    TextField("Date", text:$date ).bold()

                    TextField("Name", text:$name).bold()

                    
                }.glassEffect().textFieldStyle(.roundedBorder).padding()
                HStack{
                    Button{
                        add()
                    } label: {
                        Text("Add")
                    }.buttonStyle(.bordered).foregroundStyle(.blue).tint(.teal).fontWeight(.bold).glassEffect()
                    
                }
                List {
                    ForEach(expenses) { i in
                        VStack(spacing:10){
                            Text("AED " + i.amt).font(.title).bold()
                            HStack{
                                Text(i.shop).font(.title3).foregroundStyle(.black.opacity(0.5))
                                Spacer()
                                Text(i.date).font(.headline).foregroundStyle(.black.opacity(0.5))
                            }.bold()
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            editingExpense = i
                            editAmt = i.amt
                            editDate = i.date
                            editName = i.shop
                        }
                    }
                    .onDelete { offsets in
                        for index in offsets {
                            if let value = Int(expenses[index].amt) {
                                if total_week_spent > 0{
                                    total_week_spent -= value
                                }
                                else{
                                    total_week_spent = 0
                                }
                            }
                        }
                        expenses.remove(atOffsets: offsets)
                    }
                }.scrollContentBackground(.hidden)
                .sheet(item: $editingExpense) { exp in
                    NavigationStack {
                        Form {
                            Section(header: Text("Edit Expense")) {
                                TextField("Amount", text: $editAmt)
                                    .keyboardType(.numberPad).bold()

                                TextField("Date", text: $editDate).bold()

                                TextField("Name", text: $editName).bold()

                            }
                        }
                        .navigationTitle("Edit")
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Cancel") { editingExpense = nil }
                            }
                            ToolbarItem(placement: .confirmationAction) {
                                Button("Save") { saveEdits(for: exp) }
                            }
                        }
                    }
                }
                Text("Total Weekly Spent = AED \(total_week_spent)").font(.title3).bold().padding()
            }
           
            
            
           
        }
    }
    func add(){
        if amt == ""{}
        else if date == ""{}
        else if name == ""{}
        else{
            expenses.append(Expenses(amt:amt, date:date, shop:name))
            print(expenses)
            total_week_spent+=Int(amt) ?? 0
        }
    }
    func saveEdits(for original: Expenses) {
        guard let idx = expenses.firstIndex(where: { $0.id == original.id }) else {
            editingExpense = nil
            return
        }
        let oldAmt = Int(expenses[idx].amt) ?? 0
        let newAmt = Int(editAmt) ?? oldAmt

        // Update the model
        expenses[idx].amt = String(newAmt)
        expenses[idx].date = editDate
        expenses[idx].shop = editName

        // Adjust totals by difference
        let diff = newAmt - oldAmt
        total_week_spent += diff

        // Dismiss and clear edit fields
        editingExpense = nil
    }
    
}
struct ExpView: View {
    @Binding var weekly_bud:Int
    @Binding var total_week_spent:Int
    @Binding var total_month_spent:Int
    @Binding var monthly_bud:Int
    @Binding var expenses:[Expenses]

    @State private var dateFilter: String = "" // single source of truth for filtering
    @State private var amtFilter: String = ""
    @State private var nameFilter: String = ""
    var filteredExpensesd: [Expenses] {
        if dateFilter.isEmpty {
            return expenses
        } else {
           
            return expenses.filter { $0.date.localizedCaseInsensitiveContains(dateFilter)
                }
        }
    }
    var filteredExpensesa: [Expenses] {
        if amtFilter.isEmpty {
            return expenses
        } else {
           
            return expenses.filter { $0.amt.localizedCaseInsensitiveContains(amtFilter)
                }
        }
    }

    var body: some View {
        ZStack{
            Color.yellow.opacity(0.35).ignoresSafeArea()
            
            VStack {
                HStack{
                    
                    Label("EXPENSES",systemImage: "wallet.bifold.fill").font(.largeTitle).bold()}
                
                HStack {
                    TextField("Filter by date", text: $dateFilter)
                        .textFieldStyle(.roundedBorder).glassEffect().bold()
                    
                    TextField("Filter by amt", text: $amtFilter)
                        .textFieldStyle(.roundedBorder).glassEffect().bold()
                    Button("Clear") { dateFilter = ""
                        amtFilter=""
                    nameFilter=""}.buttonStyle(.bordered).foregroundStyle(.red).tint(.red).fontWeight(.bold).glassEffect()
                }
                .padding(.horizontal)
                
                if dateFilter != ""{
                    List {
                        ForEach(filteredExpensesd) { i in
                            VStack(spacing:10){
                                Text("AED " + i.amt).font(.title).bold()
                                HStack{
                                    Text(i.shop).font(.title3).foregroundStyle(.black.opacity(0.5))
                                    Spacer()
                                    Text(i.date).font(.headline).foregroundStyle(.black.opacity(0.5))
                                }.bold()
                            }
                            .contentShape(Rectangle())
                        }
                        .onDelete { offsets in
                            // Map offsets from filtered array back to original indices
                            let idsToDelete = offsets.map { filteredExpensesd[$0].id }
                            for id in idsToDelete {
                                if let idx = expenses.firstIndex(where: { $0.id == id }) {
                                    if let value = Int(expenses[idx].amt) {
                                        if total_week_spent > 0 {
                                            total_week_spent -= value
                                        } else {
                                            total_week_spent = 0
                                        }
                                    }
                                    expenses.remove(at: idx)
                                }
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)}
                else if amtFilter != ""{
                    List {
                        ForEach(filteredExpensesa) { i in
                            VStack(spacing:10){
                                Text("AED " + i.amt).font(.title).bold()
                                HStack{
                                    Text(i.shop).font(.title3).foregroundStyle(.black.opacity(0.5))
                                    Spacer()
                                    Text(i.date).font(.headline).foregroundStyle(.black.opacity(0.5))
                                }.bold()
                            }
                            .contentShape(Rectangle())
                        }
                        .onDelete { offsets in
                            // Map offsets from filtered array back to original indices
                            let idsToDelete = offsets.map { filteredExpensesa[$0].id }
                            for id in idsToDelete {
                                if let idx = expenses.firstIndex(where: { $0.id == id }) {
                                    if let value = Int(expenses[idx].amt) {
                                        if total_week_spent > 0 {
                                            total_week_spent -= value
                                        } else {
                                            total_week_spent = 0
                                        }
                                    }
                                    expenses.remove(at: idx)
                                }
                            }
                        }
                    }
                    .scrollContentBackground(.hidden)}
                else{
                    if dateFilter == ""   {List {
                        ForEach(expenses) { i in
                            VStack(spacing:10){
                                Text("AED " + i.amt).font(.title).bold()
                                HStack{
                                    Text(i.shop).font(.title3).foregroundStyle(.black.opacity(0.5))
                                    Spacer()
                                    Text(i.date).font(.headline).foregroundStyle(.black.opacity(0.5))
                                }.bold()
                            }
                            .contentShape(Rectangle())
                            
                            }
                        
                      
                    }.scrollContentBackground(.hidden)}
                }
                
                Text("Total Weekly Spent = AED \(total_week_spent)")
                    .font(.title3).bold().padding()
            }
        }
    }
}
#Preview {
    ContentView()
}

