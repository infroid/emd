/// The names of medicines that the check knows, so that it can say "not known" of all others.
///
/// From the National List of Essential Medicines 2022 of the Ministry of Health (`docs/findings/dose-limits.md`), without vaccines
/// and what is no medicine, and with the names of the samples and some that are common in India. Names only: a name on this list says nothing
/// about clashes.
library;

const _national =
    'mesalazine|fluorouracil|mercaptopurine|abacavir|lamivudine|acetazolamide|acetylsalicylic acid|actinomycin d|activated charcoal|'
    'acyclovir|adenosine|adrenaline|albendazole|allopurinol|all-trans retinoic acid|alprostadil|amikacin|amiodarone|amitriptyline|'
    'amlodipine|amoxicillin|clavulanic acid|amphotericin b|ampicillin|arsenic trioxide|artemether|lumefantrine|artesunate|sulphadoxine|'
    'pyrimethamine|ascorbic acid|vitamin c|atazanavir|ritonavir|atorvastatin|atracurium|atropine|azathioprine|azithromycin|baclofen|'
    'bedaquiline|bendamustine|benzathine benzylpenicillin|benzoyl peroxide|benzylpenicillin|betamethasone|bicalutamide|bisacodyl|'
    'bleomycin|bortezomib|budesonide|formoterol|bupivacaine|buprenorphine|naloxone|caffeine|calamine|calcium carbonate|calcium folinate|'
    'calcium gluconate|capecitabine|carbamazepine|carbimazole|carboplatin|carboxymethyl cellulose|cefadroxil|cefazolin|cefixime|'
    'cefotaxime|ceftazidime|ceftriaxone|cefuroxime|cetirizine|chlorambucil|chlorhexidine|chloroquine|cholecalciferol|ciprofloxacin|'
    'cisplatin|clarithromycin|clindamycin|clobazam|clofazimine|clomiphene|clomipramine|clonazepam|clopidogrel|clotrimazole|cloxacillin|'
    'clozapine|coal tar|salicylic acid|colchicine|co-trimoxazole|cyclophosphamide|cycloserine|cyclosporine|cytosine arabinoside|'
    'penicillamine|dabigatran|dacarbazine|daclatasvir|dapsone|darunavir|daunorubicin|delamanid|desferrioxamine|dexamethasone|dextran|'
    'diazepam|diclofenac|dicyclomine|diethylcarbamazine|digoxin|diltiazem|dinoprostone|dobutamine|docetaxel|dolutegravir|domperidone|'
    'donepezil|dopamine|doxorubicin|doxycycline|efavirenz|enalapril|enoxaparin|entecavir|erythropoietin|escitalopram|esmolol|ethambutol|'
    'ethinylestradiol|levonorgestrel|ethionamide|etoposide|fentanyl|ferrous salts|ferrous sulphate|folic acid|filgrastim|fluconazole|'
    'fludrocortisone|flunarizine|fluorescein|fluoxetine|fluphenazine|framycetin|furosemide|fusidic acid|gefitinib|gemcitabine|gentamicin|'
    'glimepiride|glucose|glycerin|glyceryl trinitrate|glycopyrrolate|griseofulvin|haloperidol|halothane|heparin|homatropine|'
    'human chorionic gonadotropin|hydrochlorothiazide|hydrocortisone|hydrogen peroxide|hydroxocobalamin|hydroxychloroquine|'
    'hydroxypropyl methylcellulose|hydroxyurea|hyoscine butylbromide|ibuprofen|ifosfamide|imatinib|insulin|insulin glargine|ipratropium|'
    'irinotecan|iron sucrose|isoflurane|isoniazid|isosorbide dinitrate|ispaghula|itraconazole|ivermectin|ketamine|labetalol|lactulose|'
    'asparaginase|latanoprost|lenalidomide|letrozole|leuprolide|levetiracetam|levodopa|carbidopa|levofloxacin|levothyroxine|lignocaine|'
    'linezolid|lithium|loperamide|lopinavir|lorazepam|magnesium sulphate|mannitol|mebendazole|medroxyprogesterone|mefenamic acid|'
    'mefloquine|melphalan|meropenem|mesna|metformin|methotrexate|methylergometrine|methylprednisolone|methylthioninium chloride|'
    'metoclopramide|metoprolol|metronidazole|midazolam|mifepristone|miltefosine|misoprostol|montelukast|morphine|moxifloxacin|mupirocin|'
    'mycophenolate mofetil|acetylcysteine|natamycin|neostigmine|nevirapine|nicotine|nifedipine|nitrofurantoin|nitrous oxide|noradrenaline|'
    'norethisterone|nystatin|omeprazole|ondansetron|oral rehydration salts|ormeloxifene|oxaliplatin|oxygen|oxytocin|paclitaxel|'
    'pantoprazole|para-aminosalicylic acid|paracetamol|paromomycin|permethrin|pheniramine|phenobarbitone|phenoxymethyl penicillin|'
    'phenylephrine|phenytoin|phytomenadione|vitamin k|pilocarpine|piperacillin|tazobactam|podophyllin|potassium chloride|'
    'potassium permanganate|povidone iodine|pralidoxime|praziquantel|prednisolone|primaquine|procaine benzylpenicillin|proparacaine|'
    'propofol|propranolol|protamine|pyrazinamide|pyridoxine|quinine|raltegravir|ramipril|ribavirin|riboflavin|rifampicin|ringer lactate|'
    'risperidone|rituximab|salbutamol|sevoflurane|silver sulphadiazine|sodium bicarbonate|sodium chloride|sodium nitrite|'
    'sodium nitroprusside|sodium thiosulphate|sodium valproate|sofosbuvir|somatostatin|spironolactone|streptokinase|streptomycin|'
    'succinylcholine|sulfasalazine|sumatriptan|tacrolimus|tamoxifen|telmisartan|temozolomide|tenecteplase|teneligliptin|tenofovir|'
    'terbinafine|thalidomide|thiamine|thiopentone|timolol|tiotropium|tramadol|tranexamic acid|trastuzumab|trihexyphenidyl|tropicamide|'
    'valganciclovir|vancomycin|vecuronium|verapamil|vinblastine|vincristine|vitamin a|warfarin|xylometazoline|zidovudine|zinc sulphate|'
    'zoledronic acid|zolpidem';

/// Other words for what is above, and medicines with a limit that the national list leaves out.
const _others =
    'aspirin|acetaminophen|frusemide|cotrimoxazole|trimethoprim|sulfamethoxazole|normal saline|saline|thyroxine|clavulanate|'
    'glibenclamide|atenolol|levocetirizine|rosuvastatin|sitagliptin|vildagliptin|dapagliflozin|empagliflozin|rabeprazole|levosalbutamol|'
    'albumin|packed red cells|whole blood|platelets|fresh frozen plasma';

final Set<String> knownNames = {..._national.split('|'), ..._others.split('|')};

/// What may stand beside a name without changing what is inside: a form, a salt, how strong or how fast it is.
const neutralWords = {
  'tablet',
  'tablets',
  'tab',
  'capsule',
  'capsules',
  'cap',
  'syrup',
  'suspension',
  'solution',
  'drops',
  'injection',
  'inj',
  'cream', //
  'ointment',
  'gel',
  'nebules',
  'nebule',
  'inhaler',
  'spray',
  'sachet',
  'sr',
  'xr',
  'er',
  'mr',
  'cr',
  'od',
  'ip',
  'bp',
  'usp', //
  'sodium',
  'potassium',
  'hydrochloride',
  'hcl',
  'succinate',
  'tartrate',
  'besylate',
  'trihydrate',
  'phosphate',
  'sulphate',
  'maleate', //
  'mg', 'mcg', 'g', 'ml', 'iu', 'units',
};
